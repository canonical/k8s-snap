// Copyright 2026 Canonical, Ltd.

import crypto from 'node:crypto';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { pathToFileURL } from 'node:url';
import zlib from 'node:zlib';

const ARTIFACT_SERVICE = 'twirp/github.actions.results.api.v1.ArtifactService';
const UUID_SUFFIX_RE = /-[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const INVALID_PATH_CHARS = ['"', ':', '<', '>', '|', '*', '?', '\r', '\n'];
const INVALID_NAME_CHARS = [...INVALID_PATH_CHARS, '\\', '/'];
const NON_RETRYABLE_STATUSES = new Set([400, 401, 403, 404, 422]);
const MAX_ZIP_SIZE = 0xffffffff;
const MAX_ZIP_ENTRIES = 0xffff;
const IO_CHUNK_BYTES = 4 * 1024 * 1024;
const DEFAULT_SINGLE_PUT_LIMIT = 32 * 1024 * 1024;
const DEFAULT_BLOCK_SIZE = 8 * 1024 * 1024;
const DEFAULT_BLOCK_CONCURRENCY = 4;
const DEFAULT_MAX_JITTER_MS = 5000;
const MAX_RETRY_AFTER_SECONDS = 60;

export class UploadError extends Error {
  constructor(message, { status = null, retryable = false, retryAfterSeconds = null } = {}) {
    super(message);
    this.name = 'UploadError';
    this.status = status;
    this.retryable = retryable;
    this.retryAfterSeconds = retryAfterSeconds;
  }
}

export function escapeCommandData(value) {
  return String(value).replaceAll('%', '%25').replaceAll('\r', '%0D').replaceAll('\n', '%0A');
}

function emitCommand(cmd, message, log = console.log) {
  log(`::${cmd}::${escapeCommandData(message)}`);
}

function getInput(env, name, fallback = '') {
  const value = env[`INPUT_${name.toUpperCase()}`];
  return value === undefined ? fallback : value;
}

function readIntInput(env, name, fallback, { min = 0, max = Number.MAX_SAFE_INTEGER } = {}) {
  const raw = getInput(env, name, fallback).trim() || fallback;
  if (!/^\d+$/.test(raw)) {
    throw new Error(`Invalid ${name}: expected integer, got "${raw}"`);
  }
  const value = Number.parseInt(raw, 10);
  if (value < min || value > max) {
    throw new Error(`Invalid ${name}: expected integer in [${min}, ${max}], got ${value}`);
  }
  return value;
}

function readBoolInput(env, name, fallback) {
  const raw = (getInput(env, name, fallback).trim() || fallback).toLowerCase();
  if (raw === 'true') return true;
  if (raw === 'false') return false;
  throw new Error(`Invalid ${name}: expected "true" or "false", got "${raw}"`);
}

export function validateArtifactName(name) {
  if (!name) throw new Error('Artifact name must not be empty');
  for (const ch of INVALID_NAME_CHARS) {
    if (name.includes(ch)) {
      throw new Error(`Artifact name "${name}" contains invalid character ${JSON.stringify(ch)}`);
    }
  }
}

export function parseInputs(env = process.env, log = console.log) {
  const name = getInput(env, 'name').trim();
  validateArtifactName(name);

  const pathInput = getInput(env, 'path');
  if (!pathInput.trim()) throw new Error('Input "path" must not be empty');

  const ifNoFilesFound = (getInput(env, 'if-no-files-found', 'warn').trim() || 'warn').toLowerCase();
  if (!['warn', 'error', 'ignore'].includes(ifNoFilesFound)) {
    throw new Error(`Invalid if-no-files-found: "${ifNoFilesFound}"`);
  }

  const rawRetention = getInput(env, 'retention-days').trim();
  let retentionDays = rawRetention ? readIntInput({ 'INPUT_RETENTION-DAYS': rawRetention }, 'retention-days', '1', { min: 1 }) : null;
  const rawRepoLimit = (env.GITHUB_RETENTION_DAYS || '').trim();
  if (retentionDays !== null && /^\d+$/.test(rawRepoLimit)) {
    const repoLimit = Number.parseInt(rawRepoLimit, 10);
    if (repoLimit > 0 && retentionDays > repoLimit) {
      emitCommand('warning', `retention-days (${retentionDays}) exceeds repository limit (${repoLimit}); clamping`, log);
      retentionDays = repoLimit;
    }
  }

  return {
    name,
    path: pathInput,
    ifNoFilesFound,
    retentionDays,
    compressionLevel: readIntInput(env, 'compression-level', '6', { min: 0, max: 9 }),
    includeHiddenFiles: readBoolInput(env, 'include-hidden-files', 'false'),
    maxAttempts: readIntInput(env, 'max-attempts', '3', { min: 1 }),
    attemptTimeoutSeconds: readIntInput(env, 'attempt-timeout-seconds', '120', { min: 1 }),
    retryWaitSeconds: readIntInput(env, 'retry-wait-seconds', '10', { min: 0 }),
    freshNameOnRetry: readBoolInput(env, 'fresh-name-on-retry', 'true'),
  };
}

function hasGlobChars(pattern) {
  return /[*?[]/.test(pattern);
}

function safeStat(filePath) {
  try {
    return fs.statSync(filePath);
  } catch (err) {
    if (err && (err.code === 'ENOENT' || err.code === 'ENOTDIR')) return null;
    throw err;
  }
}

function walkDir(dirPath, includeHidden, visited = new Set()) {
  const realDir = fs.realpathSync(dirPath);
  if (visited.has(realDir)) return [];
  visited.add(realDir);

  const files = [];
  const entries = fs.readdirSync(dirPath, { withFileTypes: true }).sort((a, b) => a.name.localeCompare(b.name));
  for (const entry of entries) {
    if (!includeHidden && entry.name.startsWith('.')) continue;
    const fullPath = path.join(dirPath, entry.name);
    const stat = safeStat(fullPath);
    if (!stat) continue;
    if (stat.isDirectory()) files.push(...walkDir(fullPath, includeHidden, visited));
    else if (stat.isFile()) files.push(fullPath);
  }
  return files;
}

function expandGlobWithHidden(pattern, cwd) {
  const posixPattern = pattern.split(path.sep).join('/');
  const segments = posixPattern.split('/');
  const firstGlobIdx = segments.findIndex(hasGlobChars);
  const staticPrefix = segments.slice(0, firstGlobIdx).join('/');
  const globSuffix = segments.slice(firstGlobIdx).join('/');
  const baseDir = staticPrefix ? path.resolve(cwd, staticPrefix) : posixPattern.startsWith('/') ? path.sep : cwd;
  const stat = safeStat(baseDir);
  if (!stat || !stat.isDirectory()) return [];

  return walkDir(baseDir, true).filter((filePath) => {
    const rel = path.relative(baseDir, filePath).split(path.sep).join('/');
    // Substitute leading dots so Node's glob matcher includes hidden entries.
    return path.matchesGlob(rel, globSuffix) || path.matchesGlob(rel.replace(/(^|\/)\./g, '$1\uE000'), globSuffix);
  });
}

function expandPattern(pattern, cwd, includeHidden) {
  if (!hasGlobChars(pattern)) {
    const resolved = path.resolve(cwd, pattern);
    const stat = safeStat(resolved);
    if (!stat) return { files: [], isSingleDir: false, dirPath: null };
    if (stat.isDirectory()) return { files: walkDir(resolved, includeHidden), isSingleDir: true, dirPath: resolved };
    if (stat.isFile()) return { files: [resolved], isSingleDir: false, dirPath: null };
    return { files: [], isSingleDir: false, dirPath: null };
  }

  const rawMatches = includeHidden ? expandGlobWithHidden(pattern, cwd) : fs.globSync(pattern, { cwd });
  const files = [];
  for (const match of rawMatches) {
    const abs = path.resolve(cwd, match);
    const stat = safeStat(abs);
    if (!stat) continue;
    if (stat.isDirectory()) files.push(...walkDir(abs, includeHidden));
    else if (stat.isFile()) files.push(abs);
  }
  return { files, isSingleDir: false, dirPath: null };
}

function commonAncestorDir(dirs) {
  const splitDirs = dirs.map((d) => path.resolve(d).split(path.sep));
  const prefix = [...splitDirs[0]];
  for (let i = 1; i < splitDirs.length; i++) {
    let j = 0;
    while (j < prefix.length && j < splitDirs[i].length && prefix[j] === splitDirs[i][j]) j++;
    prefix.length = j;
  }
  return prefix.length === 0 || (prefix.length === 1 && prefix[0] === '') ? path.sep : prefix.join(path.sep);
}

export function discoverFiles(pathInput, { cwd = process.cwd(), includeHidden = false } = {}) {
  const includes = [];
  const excludes = [];
  for (const raw of pathInput.split(/\r?\n/)) {
    const line = raw.trim();
    if (!line) continue;
    if (line.startsWith('!')) {
      const pat = line.slice(1).trim();
      if (pat) excludes.push(pat);
    } else {
      includes.push(line);
    }
  }

  const included = new Set();
  let singleDirPath = null;
  for (const pat of includes) {
    const result = expandPattern(pat, cwd, includeHidden);
    if (includes.length === 1 && result.isSingleDir) singleDirPath = result.dirPath;
    for (const file of result.files) included.add(file);
  }
  for (const pat of excludes) {
    for (const file of expandPattern(pat, cwd, true).files) included.delete(file);
  }

  const sortedFiles = [...included].sort();
  if (sortedFiles.length === 0) return { files: [], rootDirectory: null };

  const rootDirectory =
    singleDirPath ||
    (sortedFiles.length === 1 ? path.dirname(sortedFiles[0]) : commonAncestorDir(sortedFiles.map((f) => path.dirname(f))));

  const files = sortedFiles.map((sourcePath) => {
    const archivePath = path.relative(rootDirectory, sourcePath).split(path.sep).join('/');
    if (!archivePath || archivePath.startsWith('/') || archivePath.split('/').includes('..')) {
      throw new Error(`Invalid archive entry path: "${archivePath}"`);
    }
    for (const ch of INVALID_PATH_CHARS) {
      if (archivePath.includes(ch)) {
        throw new Error(`Archive path "${archivePath}" contains invalid character ${JSON.stringify(ch)}`);
      }
    }
    return { sourcePath, archivePath };
  });

  return { files, rootDirectory };
}

function toDosDateTime(date) {
  const year = Math.min(2107, Math.max(1980, date.getFullYear()));
  return {
    dosDate: ((year - 1980) << 9) | ((date.getMonth() + 1) << 5) | date.getDate(),
    dosTime: (date.getHours() << 11) | (date.getMinutes() << 5) | (date.getSeconds() >> 1),
  };
}

function writeAllAt(fd, buf, position) {
  let written = 0;
  while (written < buf.length) {
    written += fs.writeSync(fd, buf, written, buf.length - written, position + written);
  }
}

function readExactAt(fd, length, position) {
  const buf = Buffer.allocUnsafe(length);
  let totalRead = 0;
  while (totalRead < length) {
    const n = fs.readSync(fd, buf, totalRead, length - totalRead, position + totalRead);
    if (n === 0) throw new Error(`Unexpected EOF reading archive at offset ${position + totalRead}`);
    totalRead += n;
  }
  return buf;
}

async function computeFileSha256(filePath) {
  const hash = crypto.createHash('sha256');
  for await (const chunk of fs.createReadStream(filePath, { highWaterMark: IO_CHUNK_BYTES })) {
    hash.update(chunk);
  }
  return hash.digest('hex');
}

export async function createZipArchive(entries, zipPath, compressionLevel = 6) {
  if (entries.length > MAX_ZIP_ENTRIES) {
    throw new Error(`ZIP archive supports at most ${MAX_ZIP_ENTRIES} entries, got ${entries.length}`);
  }

  const zipFd = fs.openSync(zipPath, 'w+');
  const records = [];
  let offset = 0;

  try {
    for (const { sourcePath, archivePath } of entries) {
      const stat = fs.statSync(sourcePath);
      if (stat.size > MAX_ZIP_SIZE) throw new Error(`File "${archivePath}" exceeds 4 GiB ZIP limit`);

      const nameBuf = Buffer.from(archivePath, 'utf8');
      const method = compressionLevel === 0 ? 0 : 8;
      const { dosTime, dosDate } = toDosDateTime(stat.mtime);
      const headerOffset = offset;

      const localHeader = Buffer.alloc(30);
      localHeader.writeUInt32LE(0x04034b50, 0);
      localHeader.writeUInt16LE(20, 4);
      localHeader.writeUInt16LE(0x0800, 6);
      localHeader.writeUInt16LE(method, 8);
      localHeader.writeUInt16LE(dosTime, 10);
      localHeader.writeUInt16LE(dosDate, 12);
      localHeader.writeUInt16LE(nameBuf.length, 26);

      writeAllAt(zipFd, localHeader, offset);
      offset += localHeader.length;
      writeAllAt(zipFd, nameBuf, offset);
      offset += nameBuf.length;

      let crc = 0;
      let compSize = 0;
      let uncompSize = 0;

      if (method === 0) {
        if (stat.size > 0) {
          const srcFd = fs.openSync(sourcePath, 'r');
          const buf = Buffer.allocUnsafe(Math.min(IO_CHUNK_BYTES, stat.size));
          try {
            let n;
            while ((n = fs.readSync(srcFd, buf, 0, buf.length, null)) > 0) {
              const slice = buf.subarray(0, n);
              crc = zlib.crc32(slice, crc);
              uncompSize += n;
              compSize += n;
              writeAllAt(zipFd, slice, offset);
              offset += n;
              if (offset > MAX_ZIP_SIZE) throw new Error('ZIP archive exceeds 4 GiB limit');
            }
          } finally {
            fs.closeSync(srcFd);
          }
        }
      } else {
        const deflater = zlib.createDeflateRaw({ level: compressionLevel });
        const reader = fs.createReadStream(sourcePath, { highWaterMark: IO_CHUNK_BYTES });
        try {
          reader.on('data', (chunk) => {
            crc = zlib.crc32(chunk, crc);
            uncompSize += chunk.length;
          });
          reader.on('error', (err) => deflater.destroy(err));
          reader.pipe(deflater);
          for await (const chunk of deflater) {
            writeAllAt(zipFd, chunk, offset);
            offset += chunk.length;
            compSize += chunk.length;
            if (offset > MAX_ZIP_SIZE) throw new Error('ZIP archive exceeds 4 GiB limit');
          }
        } finally {
          reader.destroy();
          deflater.destroy();
        }
      }

      const patch = Buffer.allocUnsafe(12);
      patch.writeUInt32LE(crc >>> 0, 0);
      patch.writeUInt32LE(compSize >>> 0, 4);
      patch.writeUInt32LE(uncompSize >>> 0, 8);
      writeAllAt(zipFd, patch, headerOffset + 14);
      records.push({ nameBuf, method, dosTime, dosDate, crc: crc >>> 0, compSize, uncompSize, mode: stat.mode, headerOffset });
    }

    const cdOffset = offset;
    for (const rec of records) {
      const cdHeader = Buffer.alloc(46);
      cdHeader.writeUInt32LE(0x02014b50, 0);
      cdHeader.writeUInt16LE((3 << 8) | 20, 4);
      cdHeader.writeUInt16LE(20, 6);
      cdHeader.writeUInt16LE(0x0800, 8);
      cdHeader.writeUInt16LE(rec.method, 10);
      cdHeader.writeUInt16LE(rec.dosTime, 12);
      cdHeader.writeUInt16LE(rec.dosDate, 14);
      cdHeader.writeUInt32LE(rec.crc, 16);
      cdHeader.writeUInt32LE(rec.compSize, 20);
      cdHeader.writeUInt32LE(rec.uncompSize, 24);
      cdHeader.writeUInt16LE(rec.nameBuf.length, 28);
      cdHeader.writeUInt32LE((((rec.mode & 0o7777) | 0o100000) << 16) >>> 0, 38);
      cdHeader.writeUInt32LE(rec.headerOffset, 42);

      writeAllAt(zipFd, cdHeader, offset);
      offset += cdHeader.length;
      writeAllAt(zipFd, rec.nameBuf, offset);
      offset += rec.nameBuf.length;
    }

    const cdSize = offset - cdOffset;
    if (offset + 22 > MAX_ZIP_SIZE) throw new Error('ZIP archive exceeds 4 GiB limit');

    const eocd = Buffer.alloc(22);
    eocd.writeUInt32LE(0x06054b50, 0);
    eocd.writeUInt16LE(records.length, 8);
    eocd.writeUInt16LE(records.length, 10);
    eocd.writeUInt32LE(cdSize, 12);
    eocd.writeUInt32LE(cdOffset, 16);
    writeAllAt(zipFd, eocd, offset);
    offset += eocd.length;
  } finally {
    fs.closeSync(zipFd);
  }

  return { size: offset, sha256: await computeFileSha256(zipPath) };
}

export function nameForAttempt(baseName, attempt, freshNameOnRetry) {
  if (attempt <= 1 || !freshNameOnRetry) return baseName;
  const freshUuid = crypto.randomUUID();
  return UUID_SUFFIX_RE.test(baseName) ? baseName.replace(UUID_SUFFIX_RE, `-${freshUuid}`) : `${baseName}-${freshUuid}`;
}

export function parseBackendIds(runtimeToken) {
  const parts = String(runtimeToken || '').split('.');
  if (parts.length !== 3) throw new UploadError('ACTIONS_RUNTIME_TOKEN is not a valid JWT', { retryable: false });
  let claims;
  try {
    claims = JSON.parse(Buffer.from(parts[1], 'base64url').toString('utf8'));
  } catch {
    throw new UploadError('ACTIONS_RUNTIME_TOKEN payload is not valid JSON', { retryable: false });
  }
  for (const scope of String(claims.scp || '').split(/\s+/)) {
    const segments = scope.split(':');
    if (segments[0] === 'Actions.Results' && segments.length === 3) {
      return { workflowRunBackendId: segments[1], workflowJobRunBackendId: segments[2] };
    }
  }
  throw new UploadError('ACTIONS_RUNTIME_TOKEN has no Actions.Results scope', { retryable: false });
}

function parseHttpUrl(rawUrl, label) {
  let parsed;
  try {
    parsed = new URL(rawUrl);
  } catch {
    throw new UploadError(`Invalid ${label} URL`, { retryable: false });
  }
  if (parsed.protocol !== 'http:' && parsed.protocol !== 'https:') {
    throw new UploadError(`Unsupported ${label} protocol: ${parsed.protocol}`, { retryable: false });
  }
  return parsed;
}

export function maskSignedUrl(rawUrl, log = console.log) {
  try {
    const sig = new URL(rawUrl).searchParams.get('sig');
    if (sig) {
      emitCommand('add-mask', sig, log);
      emitCommand('add-mask', encodeURIComponent(sig), log);
    }
  } catch {
    // Ignore unparseable URLs; validation fails immediately after.
  }
}

function httpError(label, res, freshNameOnRetry, detail = '') {
  const retryable = NON_RETRYABLE_STATUSES.has(res.status)
    ? false
    : res.status === 409
      ? freshNameOnRetry
      : res.status === 408 || res.status === 429 || (res.status >= 500 && res.status <= 599);
  let retryAfterSeconds = null;
  if (res.status === 429) {
    const raw = res.headers.get('retry-after')?.trim() || '';
    if (/^\d+$/.test(raw)) {
      const parsed = Number.parseInt(raw, 10);
      if (parsed > 0) retryAfterSeconds = Math.min(parsed, MAX_RETRY_AFTER_SECONDS);
    }
  }
  return new UploadError(`${label} failed with HTTP ${res.status}${detail}`, {
    status: res.status,
    retryable,
    retryAfterSeconds,
  });
}

async function twirpPost(baseUrl, token, method, payload, { signal, freshNameOnRetry, log }) {
  const res = await fetch(new URL(`/${ARTIFACT_SERVICE}/${method}`, baseUrl), {
    method: 'POST',
    headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
    body: JSON.stringify(payload),
    signal,
  });

  const rawText = await res.text();
  let parsed = null;
  try {
    parsed = JSON.parse(rawText);
  } catch {
    parsed = null;
  }

  const signedUrl = parsed && typeof parsed === 'object' ? parsed.signed_upload_url || parsed.signedUploadUrl : null;
  if (typeof signedUrl === 'string') maskSignedUrl(signedUrl, log);

  if (!res.ok) {
    const apiMsg = typeof parsed?.msg === 'string' ? parsed.msg : '';
    if (apiMsg.toLowerCase().includes('insufficient usage')) {
      throw new UploadError(`Artifact storage quota exceeded (${res.status})`, { status: res.status, retryable: false });
    }
    throw httpError(method, res, freshNameOnRetry, apiMsg ? `: ${apiMsg.slice(0, 200)}` : '');
  }
  if (!parsed || typeof parsed !== 'object') {
    throw new UploadError(`${method} returned non-JSON response (HTTP ${res.status})`, { status: res.status, retryable: true });
  }
  return parsed;
}

async function uploadBlob(signedUploadUrl, zipPath, zipSize, { signal, freshNameOnRetry, singlePutLimit, blockSize, concurrency, log }) {
  parseHttpUrl(signedUploadUrl, 'signed_upload_url');
  maskSignedUrl(signedUploadUrl, log);

  if (zipSize <= singlePutLimit) {
    const res = await fetch(signedUploadUrl, {
      method: 'PUT',
      headers: {
        'x-ms-blob-type': 'BlockBlob',
        'Content-Type': 'application/zip',
        'Content-Length': String(zipSize),
      },
      body: fs.readFileSync(zipPath),
      signal,
    });
    await res.text();
    if (!res.ok) throw httpError('Blob upload', res, freshNameOnRetry);
    return;
  }

  // Append block query params verbatim so Azure SAS signature encoding stays intact.
  const sep = signedUploadUrl.includes('?') ? '&' : '?';
  const blockCount = Math.ceil(zipSize / blockSize);
  const blockIds = Array.from({ length: blockCount }, (_, i) => Buffer.from(String(i).padStart(6, '0')).toString('base64'));

  const innerController = new AbortController();
  const onParentAbort = () => innerController.abort(signal.reason);
  if (signal.aborted) innerController.abort(signal.reason);
  else signal.addEventListener('abort', onParentAbort, { once: true });

  const fd = fs.openSync(zipPath, 'r');
  try {
    let nextIndex = 0;
    const worker = async () => {
      while (!innerController.signal.aborted) {
        const idx = nextIndex++;
        if (idx >= blockCount) return;
        const offset = idx * blockSize;
        const length = Math.min(blockSize, zipSize - offset);
        const chunk = readExactAt(fd, length, offset);
        const res = await fetch(`${signedUploadUrl}${sep}comp=block&blockid=${encodeURIComponent(blockIds[idx])}`, {
          method: 'PUT',
          headers: { 'Content-Length': String(length) },
          body: chunk,
          signal: innerController.signal,
        });
        await res.text();
        if (!res.ok) {
          const err = httpError(`Block ${idx + 1}/${blockCount} upload`, res, freshNameOnRetry);
          innerController.abort(err);
          throw err;
        }
      }
    };
    try {
      await Promise.all(Array.from({ length: Math.min(concurrency, blockCount) }, worker));
    } catch (err) {
      if (innerController.signal.aborted && innerController.signal.reason instanceof UploadError) {
        throw innerController.signal.reason;
      }
      throw err;
    }
  } finally {
    signal.removeEventListener('abort', onParentAbort);
    fs.closeSync(fd);
  }

  const blockListXml = `<?xml version="1.0" encoding="utf-8"?><BlockList>${blockIds.map((id) => `<Latest>${id}</Latest>`).join('')}</BlockList>`;
  const commitRes = await fetch(`${signedUploadUrl}${sep}comp=blocklist`, {
    method: 'PUT',
    headers: {
      'Content-Type': 'application/xml',
      'Content-Length': String(Buffer.byteLength(blockListXml)),
      'x-ms-blob-content-type': 'application/zip',
    },
    body: blockListXml,
    signal,
  });
  await commitRes.text();
  if (!commitRes.ok) throw httpError('Block list commit', commitRes, freshNameOnRetry);
}

export async function uploadArchive({
  baseUrl,
  runtimeToken,
  name,
  zipPath,
  zipSize,
  sha256,
  retentionDays = null,
  maxAttempts = 3,
  attemptTimeoutSeconds = 120,
  retryWaitSeconds = 10,
  freshNameOnRetry = true,
  singlePutLimit = DEFAULT_SINGLE_PUT_LIMIT,
  blockSize = DEFAULT_BLOCK_SIZE,
  concurrency = DEFAULT_BLOCK_CONCURRENCY,
  maxJitterMs = DEFAULT_MAX_JITTER_MS,
  log = console.log,
}) {
  const parsedBaseUrl = parseHttpUrl(baseUrl, 'ACTIONS_RESULTS_URL');
  const { workflowRunBackendId, workflowJobRunBackendId } = parseBackendIds(runtimeToken);
  const digest = `sha256:${sha256}`;

  for (let attempt = 1; attempt <= maxAttempts; attempt++) {
    const attemptName = nameForAttempt(name, attempt, freshNameOnRetry);
    const controller = new AbortController();
    const timer = setTimeout(() => {
      controller.abort(
        new UploadError(`Attempt ${attempt}/${maxAttempts} timed out after ${attemptTimeoutSeconds}s`, { retryable: true }),
      );
    }, attemptTimeoutSeconds * 1000);

    try {
      log(`Uploading artifact "${attemptName}" (attempt ${attempt}/${maxAttempts}, ${zipSize} bytes)...`);
      const createPayload = {
        workflow_run_backend_id: workflowRunBackendId,
        workflow_job_run_backend_id: workflowJobRunBackendId,
        name: attemptName,
        version: 7,
        mime_type: 'application/zip',
        ...(retentionDays !== null ? { expires_at: new Date(Date.now() + retentionDays * 86_400_000).toISOString() } : {}),
      };
      const createResp = await twirpPost(parsedBaseUrl.origin, runtimeToken, 'CreateArtifact', createPayload, {
        signal: controller.signal,
        freshNameOnRetry,
        log,
      });
      const signedUploadUrl = createResp.signed_upload_url || createResp.signedUploadUrl;
      if (!createResp.ok || !signedUploadUrl) {
        throw new UploadError('CreateArtifact response was not ok', { retryable: true });
      }

      await uploadBlob(signedUploadUrl, zipPath, zipSize, {
        signal: controller.signal,
        freshNameOnRetry,
        singlePutLimit,
        blockSize,
        concurrency,
        log,
      });

      const finalizeResp = await twirpPost(
        parsedBaseUrl.origin,
        runtimeToken,
        'FinalizeArtifact',
        {
          workflow_run_backend_id: workflowRunBackendId,
          workflow_job_run_backend_id: workflowJobRunBackendId,
          name: attemptName,
          size: String(zipSize),
          hash: digest,
        },
        { signal: controller.signal, freshNameOnRetry, log },
      );
      const artifactId = finalizeResp.artifact_id ?? finalizeResp.artifactId;
      if (!finalizeResp.ok || artifactId === undefined || artifactId === null) {
        throw new UploadError('FinalizeArtifact response was not ok', { retryable: true });
      }

      log(`Uploaded artifact "${attemptName}" (id=${artifactId}, ${digest})`);
      return { artifactId: String(artifactId), artifactDigest: digest, artifactName: attemptName, size: zipSize, attempts: attempt };
    } catch (rawErr) {
      const err = controller.signal.aborted && controller.signal.reason instanceof Error ? controller.signal.reason : rawErr;
      const retryable = err instanceof UploadError ? err.retryable : true;
      if (!retryable || attempt === maxAttempts) throw err;

      const baseWaitMs = (err instanceof UploadError && err.retryAfterSeconds ? err.retryAfterSeconds : retryWaitSeconds) * 1000;
      const waitMs = baseWaitMs + (maxJitterMs > 0 ? crypto.randomInt(0, maxJitterMs) : 0);
      emitCommand('warning', `Artifact upload attempt ${attempt}/${maxAttempts} failed (${err.message}); retrying in ${(waitMs / 1000).toFixed(1)}s`, log);
      await new Promise((resolve) => setTimeout(resolve, waitMs));
    } finally {
      clearTimeout(timer);
    }
  }

  throw new UploadError('Artifact upload exhausted all retry attempts', { retryable: false });
}

function writeOutputs(outputPath, outputs) {
  if (!outputPath) return;
  const lines = Object.entries(outputs).map(([key, value]) => {
    const str = String(value);
    if (/[\r\n]/.test(str)) throw new Error(`Output "${key}" contains invalid newline characters`);
    return `${key}=${str}`;
  });
  fs.appendFileSync(outputPath, `${lines.join('\n')}\n`, 'utf8');
}

export async function runAction({
  env = process.env,
  cwd = process.cwd(),
  log = console.log,
  singlePutLimit = DEFAULT_SINGLE_PUT_LIMIT,
  blockSize = DEFAULT_BLOCK_SIZE,
  concurrency = DEFAULT_BLOCK_CONCURRENCY,
  maxJitterMs = DEFAULT_MAX_JITTER_MS,
} = {}) {
  const inputs = parseInputs(env, log);
  const { files } = discoverFiles(inputs.path, { cwd, includeHidden: inputs.includeHiddenFiles });

  if (files.length === 0) {
    const message = `No files were found for path: ${inputs.path.replace(/\s+/g, ' ').trim()}`;
    if (inputs.ifNoFilesFound === 'error') throw new UploadError(message, { retryable: false });
    if (inputs.ifNoFilesFound === 'warn') emitCommand('warning', message, log);
    else log(message);
    return { uploaded: false };
  }

  if (!env.ACTIONS_RESULTS_URL || !env.ACTIONS_RUNTIME_TOKEN) {
    throw new UploadError('ACTIONS_RESULTS_URL and ACTIONS_RUNTIME_TOKEN are required', { retryable: false });
  }

  const zipPath = path.join(env.RUNNER_TEMP || os.tmpdir(), `upload-artifact-${crypto.randomUUID()}.zip`);
  try {
    log(`Archiving ${files.length} file(s) with compression-level=${inputs.compressionLevel}...`);
    const { size, sha256 } = await createZipArchive(files, zipPath, inputs.compressionLevel);
    const result = await uploadArchive({
      baseUrl: env.ACTIONS_RESULTS_URL,
      runtimeToken: env.ACTIONS_RUNTIME_TOKEN,
      name: inputs.name,
      zipPath,
      zipSize: size,
      sha256,
      retentionDays: inputs.retentionDays,
      maxAttempts: inputs.maxAttempts,
      attemptTimeoutSeconds: inputs.attemptTimeoutSeconds,
      retryWaitSeconds: inputs.retryWaitSeconds,
      freshNameOnRetry: inputs.freshNameOnRetry,
      singlePutLimit,
      blockSize,
      concurrency,
      maxJitterMs,
      log,
    });
    writeOutputs(env.GITHUB_OUTPUT, { 'artifact-id': result.artifactId, 'artifact-digest': result.artifactDigest });
    return { uploaded: true, ...result };
  } finally {
    fs.rmSync(zipPath, { force: true });
  }
}

async function main() {
  try {
    await runAction();
    // Exit explicitly so leaked HTTP keep-alive sockets cannot stall the step.
    process.exit(0);
  } catch (err) {
    emitCommand('error', err instanceof Error ? err.message : String(err));
    process.exit(1);
  }
}

if (process.argv[1] && import.meta.url === pathToFileURL(path.resolve(process.argv[1])).href) {
  main();
}
