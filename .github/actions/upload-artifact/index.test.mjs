// Copyright 2026 Canonical, Ltd.

import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import crypto from 'node:crypto';
import fs from 'node:fs';
import http from 'node:http';
import os from 'node:os';
import path from 'node:path';
import test from 'node:test';

import {
  UploadError,
  createZipArchive,
  discoverFiles,
  escapeCommandData,
  nameForAttempt,
  parseBackendIds,
  parseInputs,
  runAction,
  uploadArchive,
} from './index.mjs';

const UUID_SUFFIX_RE = /-[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

function makeRuntimeToken(runId = 'run-backend-1', jobId = 'job-backend-2') {
  const header = Buffer.from(JSON.stringify({ alg: 'none', typ: 'JWT' })).toString('base64url');
  const payload = Buffer.from(
    JSON.stringify({ scp: `Actions.ExampleScope Actions.Results:${runId}:${jobId}` }),
  ).toString('base64url');
  return `${header}.${payload}.sig`;
}

function inspectZipWithPython(zipBytes) {
  const tmpFile = path.join(os.tmpdir(), `verify-zip-${crypto.randomUUID()}.zip`);
  fs.writeFileSync(tmpFile, zipBytes);
  try {
    const out = execFileSync(
      'python3',
      [
        '-c',
        [
          'import json, sys, zipfile',
          'with zipfile.ZipFile(sys.argv[1]) as zf:',
          '    assert zf.testzip() is None',
          '    out = {info.filename: {"data": zf.read(info.filename).decode("utf-8", "replace"), "compress_type": info.compress_type} for info in zf.infolist()}',
          '    print(json.dumps(out))',
        ].join('\n'),
        tmpFile,
      ],
      { encoding: 'utf8' },
    );
    return JSON.parse(out);
  } finally {
    fs.rmSync(tmpFile, { force: true });
  }
}

async function startMockServer(handler) {
  const server = http.createServer(async (req, res) => {
    const chunks = [];
    for await (const chunk of req) {
      chunks.push(chunk);
    }
    const body = Buffer.concat(chunks);
    await handler(req, res, body);
  });
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  const { port } = server.address();
  return {
    baseUrl: `http://127.0.0.1:${port}`,
    close: () =>
      new Promise((resolve) => {
        server.closeAllConnections();
        server.close(resolve);
      }),
  };
}

function makeTempWorkspace() {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'upload-artifact-test-'));
  return {
    dir,
    cleanup: () => fs.rmSync(dir, { recursive: true, force: true }),
  };
}

test('single file, directory, and multi-file glob ZIP layouts match Python zipfile', async () => {
  const ws = makeTempWorkspace();
  try {
    fs.mkdirSync(path.join(ws.dir, 'results'), { recursive: true });
    fs.writeFileSync(path.join(ws.dir, 'results', 'result.json'), '{"status":"passed"}');
    fs.writeFileSync(path.join(ws.dir, 'results', 'empty.txt'), '');

    const single = discoverFiles('results/result.json', { cwd: ws.dir });
    assert.deepEqual(
      single.files.map((f) => f.archivePath),
      ['result.json'],
    );
    const singleZip = path.join(ws.dir, 'single.zip');
    await createZipArchive(single.files, singleZip, 6);
    const singleExtracted = inspectZipWithPython(fs.readFileSync(singleZip));
    assert.deepEqual(Object.keys(singleExtracted), ['result.json']);
    assert.equal(singleExtracted['result.json'].data, '{"status":"passed"}');
    assert.equal(singleExtracted['result.json'].compress_type, 8);

    const storeFiles = discoverFiles('results', { cwd: ws.dir });
    const storeZip = path.join(ws.dir, 'store.zip');
    await createZipArchive(storeFiles.files, storeZip, 0);
    const storeExtracted = inspectZipWithPython(fs.readFileSync(storeZip));
    assert.deepEqual(Object.keys(storeExtracted).sort(), ['empty.txt', 'result.json']);
    assert.equal(storeExtracted['empty.txt'].data, '');
    assert.equal(storeExtracted['result.json'].compress_type, 0);

    fs.mkdirSync(path.join(ws.dir, 'tf', 'sub'), { recursive: true });
    fs.mkdirSync(path.join(ws.dir, 'tf', '.secret'), { recursive: true });
    fs.writeFileSync(path.join(ws.dir, 'tf', 'sub', 'a.log'), 'hello');
    fs.writeFileSync(path.join(ws.dir, 'tf', '.hidden'), 'skip');
    fs.writeFileSync(path.join(ws.dir, 'tf', '.secret', 'b.log'), 'skip2');

    const dirDefault = discoverFiles('tf', { cwd: ws.dir, includeHidden: false });
    assert.deepEqual(
      dirDefault.files.map((f) => f.archivePath),
      ['sub/a.log'],
    );
    const dirZip = path.join(ws.dir, 'dir.zip');
    await createZipArchive(dirDefault.files, dirZip, 6);
    const dirExtracted = inspectZipWithPython(fs.readFileSync(dirZip));
    assert.deepEqual(Object.keys(dirExtracted), ['sub/a.log']);
    assert.equal(dirExtracted['sub/a.log'].data, 'hello');

    const dirHidden = discoverFiles('tf', { cwd: ws.dir, includeHidden: true });
    assert.deepEqual(
      dirHidden.files.map((f) => f.archivePath),
      ['.hidden', '.secret/b.log', 'sub/a.log'],
    );

    fs.mkdirSync(path.join(ws.dir, 'triage-artifacts'), { recursive: true });
    fs.writeFileSync(path.join(ws.dir, 'triage-artifacts', 'triage-result.json'), '{"ok":true}');
    fs.writeFileSync(path.join(ws.dir, 'triage-artifacts', 'triage-fix-42.bundle'), 'bundle-bytes');
    fs.writeFileSync(path.join(ws.dir, 'triage-artifacts', 'ignored.tmp'), 'nope');

    const multi = discoverFiles(
      'triage-artifacts/triage-result.json\ntriage-artifacts/triage-fix-*.bundle\n!triage-artifacts/*.tmp',
      { cwd: ws.dir },
    );
    assert.deepEqual(
      multi.files.map((f) => f.archivePath),
      ['triage-fix-42.bundle', 'triage-result.json'],
    );
    const multiZip = path.join(ws.dir, 'multi.zip');
    await createZipArchive(multi.files, multiZip, 6);
    const multiExtracted = inspectZipWithPython(fs.readFileSync(multiZip));
    assert.deepEqual(Object.keys(multiExtracted).sort(), ['triage-fix-42.bundle', 'triage-result.json']);
    assert.equal(multiExtracted['triage-fix-42.bundle'].data, 'bundle-bytes');
  } finally {
    ws.cleanup();
  }
});

test('single PUT upload, SAS sig masking, GITHUB_OUTPUT, and temp cleanup', async () => {
  const ws = makeTempWorkspace();
  const tempDir = path.join(ws.dir, 'runner-temp');
  const outputFile = path.join(ws.dir, 'github-output.txt');
  fs.mkdirSync(tempDir, { recursive: true });
  fs.mkdirSync(path.join(ws.dir, 'results'), { recursive: true });
  fs.writeFileSync(path.join(ws.dir, 'results', 'result.json'), '{"outcome":"success"}');

  const sigValue = 'aB+cD/eF=123';
  const calls = [];
  let uploadedBytes = null;

  const server = await startMockServer((req, res, body) => {
    const url = new URL(req.url, 'http://127.0.0.1');
    calls.push({ method: req.method, pathname: url.pathname, headers: req.headers });

    if (url.pathname.endsWith('/CreateArtifact')) {
      const reqJson = JSON.parse(body.toString('utf8'));
      assert.equal(reqJson.version, 7);
      assert.equal(reqJson.mime_type, 'application/zip');
      assert.equal(reqJson.workflow_run_backend_id, 'run-123');
      assert.equal(reqJson.workflow_job_run_backend_id, 'job-456');
      assert.ok(reqJson.expires_at);
      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(
        JSON.stringify({
          ok: true,
          signed_upload_url: `${server.baseUrl}/blob/item?sp=cw&sig=${encodeURIComponent(sigValue)}`,
        }),
      );
      return;
    }

    if (url.pathname === '/blob/item' && req.method === 'PUT') {
      assert.equal(req.headers['x-ms-blob-type'], 'BlockBlob');
      assert.equal(req.headers['content-type'], 'application/zip');
      uploadedBytes = body;
      res.writeHead(201);
      res.end();
      return;
    }

    if (url.pathname.endsWith('/FinalizeArtifact')) {
      const reqJson = JSON.parse(body.toString('utf8'));
      const expectedHash = `sha256:${crypto.createHash('sha256').update(uploadedBytes).digest('hex')}`;
      assert.equal(reqJson.size, String(uploadedBytes.length));
      assert.equal(reqJson.hash, expectedHash);
      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ ok: true, artifact_id: '987654321' }));
      return;
    }

    res.writeHead(404);
    res.end();
  });

  const logs = [];
  try {
    const result = await runAction({
      cwd: ws.dir,
      log: (line) => logs.push(line),
      maxJitterMs: 0,
      env: {
        INPUT_NAME: 'result-test-1',
        INPUT_PATH: 'results/result.json',
        'INPUT_RETENTION-DAYS': '7',
        'INPUT_RETRY-WAIT-SECONDS': '0',
        ACTIONS_RESULTS_URL: server.baseUrl,
        ACTIONS_RUNTIME_TOKEN: makeRuntimeToken('run-123', 'job-456'),
        RUNNER_TEMP: tempDir,
        GITHUB_OUTPUT: outputFile,
      },
    });

    assert.equal(result.uploaded, true);
    assert.equal(result.artifactId, '987654321');
    assert.equal(calls.length, 3);
    assert.ok(logs.includes(`::add-mask::${escapeCommandData(sigValue)}`));
    assert.ok(logs.includes(`::add-mask::${escapeCommandData(encodeURIComponent(sigValue))}`));

    const outputs = fs.readFileSync(outputFile, 'utf8');
    assert.match(outputs, /^artifact-id=987654321$/m);
    assert.match(outputs, new RegExp(`^artifact-digest=${result.artifactDigest}$`, 'm'));

    const extracted = inspectZipWithPython(uploadedBytes);
    assert.equal(extracted['result.json'].data, '{"outcome":"success"}');
    assert.deepEqual(fs.readdirSync(tempDir), []);
  } finally {
    await server.close();
    ws.cleanup();
  }
});

test('chunked PutBlock and PutBlockList reassembles exact ZIP archive', async () => {
  const ws = makeTempWorkspace();
  const payload = crypto.randomBytes(150 * 1024);
  fs.writeFileSync(path.join(ws.dir, 'k8s-amd64.snap'), payload);

  const blocks = new Map();
  let committedBytes = null;
  let commitContentType = null;
  let commitBlobContentType = null;

  const server = await startMockServer((req, res, body) => {
    const url = new URL(req.url, 'http://127.0.0.1');
    if (url.pathname.endsWith('/CreateArtifact')) {
      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(
        JSON.stringify({
          ok: true,
          signed_upload_url: `${server.baseUrl}/blob/snap?sp=cw&sig=test-sig`,
        }),
      );
      return;
    }

    if (url.pathname === '/blob/snap' && req.method === 'PUT') {
      const comp = url.searchParams.get('comp');
      if (comp === 'block') {
        const blockId = url.searchParams.get('blockid');
        assert.ok(blockId);
        blocks.set(blockId, body);
        res.writeHead(201);
        res.end();
        return;
      }
      if (comp === 'blocklist') {
        commitContentType = req.headers['content-type'];
        commitBlobContentType = req.headers['x-ms-blob-content-type'];
        const xml = body.toString('utf8');
        const ids = [...xml.matchAll(/<Latest>([^<]+)<\/Latest>/g)].map((m) => m[1]);
        committedBytes = Buffer.concat(ids.map((id) => blocks.get(id)));
        res.writeHead(201);
        res.end();
        return;
      }
    }

    if (url.pathname.endsWith('/FinalizeArtifact')) {
      const reqJson = JSON.parse(body.toString('utf8'));
      const digest = `sha256:${crypto.createHash('sha256').update(committedBytes).digest('hex')}`;
      assert.equal(reqJson.size, String(committedBytes.length));
      assert.equal(reqJson.hash, digest);
      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ ok: true, artifact_id: '555' }));
      return;
    }

    res.writeHead(404);
    res.end();
  });

  try {
    const result = await runAction({
      cwd: ws.dir,
      log: () => {},
      singlePutLimit: 32 * 1024,
      blockSize: 40 * 1024,
      concurrency: 3,
      maxJitterMs: 0,
      env: {
        INPUT_NAME: 'k8s-amd64.snap',
        INPUT_PATH: 'k8s-amd64.snap',
        'INPUT_COMPRESSION-LEVEL': '0',
        'INPUT_FRESH-NAME-ON-RETRY': 'false',
        'INPUT_RETRY-WAIT-SECONDS': '0',
        ACTIONS_RESULTS_URL: server.baseUrl,
        ACTIONS_RUNTIME_TOKEN: makeRuntimeToken(),
      },
    });

    assert.equal(result.uploaded, true);
    assert.equal(result.artifactId, '555');
    assert.ok(blocks.size >= 4);
    assert.equal(commitContentType, 'application/xml');
    assert.equal(commitBlobContentType, 'application/zip');

    const tmpZip = path.join(ws.dir, 'reconstructed.zip');
    fs.writeFileSync(tmpZip, committedBytes);
    const extractedSha = execFileSync(
      'python3',
      [
        '-c',
        'import hashlib, sys, zipfile; zf = zipfile.ZipFile(sys.argv[1]); assert zf.testzip() is None; print(hashlib.sha256(zf.read("k8s-amd64.snap")).hexdigest())',
        tmpZip,
      ],
      { encoding: 'utf8' },
    ).trim();
    assert.equal(extractedSha, crypto.createHash('sha256').update(payload).digest('hex'));
  } finally {
    await server.close();
    ws.cleanup();
  }
});

test('FinalizeArtifact 502 HTML retries with rotated trailing UUID', async () => {
  const ws = makeTempWorkspace();
  fs.writeFileSync(path.join(ws.dir, 'result.json'), '{"ok":true}');

  const initialUuid = '11111111-2222-3333-4444-555555555555';
  const baseName = `result-ubuntu-24-04-amd64-test-${initialUuid}`;
  const seenNames = [];
  let finalizeCount = 0;

  const server = await startMockServer((req, res, body) => {
    const url = new URL(req.url, 'http://127.0.0.1');
    if (url.pathname.endsWith('/CreateArtifact')) {
      const reqJson = JSON.parse(body.toString('utf8'));
      seenNames.push(reqJson.name);
      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ ok: true, signed_upload_url: `${server.baseUrl}/blob` }));
      return;
    }
    if (url.pathname === '/blob') {
      res.writeHead(201);
      res.end();
      return;
    }
    if (url.pathname.endsWith('/FinalizeArtifact')) {
      finalizeCount++;
      if (finalizeCount === 1) {
        res.writeHead(502, { 'Content-Type': 'text/html' });
        res.end('<html><body>502 Bad Gateway</body></html>');
        return;
      }
      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ ok: true, artifact_id: '777' }));
      return;
    }
    res.writeHead(404);
    res.end();
  });

  const logs = [];
  try {
    const result = await runAction({
      cwd: ws.dir,
      log: (line) => logs.push(line),
      maxJitterMs: 0,
      env: {
        INPUT_NAME: baseName,
        INPUT_PATH: 'result.json',
        'INPUT_MAX-ATTEMPTS': '3',
        'INPUT_RETRY-WAIT-SECONDS': '0',
        'INPUT_FRESH-NAME-ON-RETRY': 'true',
        ACTIONS_RESULTS_URL: server.baseUrl,
        ACTIONS_RUNTIME_TOKEN: makeRuntimeToken(),
      },
    });

    assert.equal(result.attempts, 2);
    assert.equal(seenNames.length, 2);
    assert.equal(seenNames[0], baseName);
    assert.notEqual(seenNames[1], baseName);
    assert.match(seenNames[1], UUID_SUFFIX_RE);
    assert.equal(seenNames[1].replace(UUID_SUFFIX_RE, ''), baseName.replace(UUID_SUFFIX_RE, ''));
    assert.ok(logs.some((line) => line.startsWith('::warning::') && line.includes('502')));
  } finally {
    await server.close();
    ws.cleanup();
  }
});

test('hanging server triggers per-attempt timeout and succeeds on attempt 2', async () => {
  const ws = makeTempWorkspace();
  const zipPath = path.join(ws.dir, 'tiny.zip');
  fs.writeFileSync(path.join(ws.dir, 'a.txt'), 'data');
  const { size, sha256 } = await createZipArchive(
    [{ sourcePath: path.join(ws.dir, 'a.txt'), archivePath: 'a.txt' }],
    zipPath,
    0,
  );

  let blobAttempts = 0;
  const server = await startMockServer((req, res) => {
    const url = new URL(req.url, 'http://127.0.0.1');
    if (url.pathname.endsWith('/CreateArtifact')) {
      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ ok: true, signed_upload_url: `${server.baseUrl}/blob` }));
      return;
    }
    if (url.pathname === '/blob') {
      blobAttempts++;
      if (blobAttempts === 1) {
        // Leave connection open until the client's attempt timeout aborts it.
        return;
      }
      res.writeHead(201);
      res.end();
      return;
    }
    if (url.pathname.endsWith('/FinalizeArtifact')) {
      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ ok: true, artifact_id: '888' }));
      return;
    }
    res.writeHead(404);
    res.end();
  });

  try {
    const result = await uploadArchive({
      baseUrl: server.baseUrl,
      runtimeToken: makeRuntimeToken(),
      name: 'hanging-test',
      zipPath,
      zipSize: size,
      sha256,
      maxAttempts: 2,
      attemptTimeoutSeconds: 0.2,
      retryWaitSeconds: 0,
      maxJitterMs: 0,
      log: () => {},
    });

    assert.equal(blobAttempts, 2);
    assert.equal(result.attempts, 2);
    assert.equal(result.artifactId, '888');
  } finally {
    await server.close();
    ws.cleanup();
  }
});

test('non-retryable 403 and 409 without fresh-name-on-retry fail fast without retrying', async () => {
  const ws = makeTempWorkspace();
  fs.writeFileSync(path.join(ws.dir, 'a.txt'), 'data');

  let createCalls = 0;
  let statusToReturn = 403;
  const server = await startMockServer((req, res) => {
    createCalls++;
    res.writeHead(statusToReturn, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ msg: statusToReturn === 403 ? 'forbidden' : 'conflict' }));
  });

  try {
    await assert.rejects(
      () =>
        runAction({
          cwd: ws.dir,
          log: () => {},
          maxJitterMs: 0,
          env: {
            INPUT_NAME: 'forbidden-artifact',
            INPUT_PATH: 'a.txt',
            'INPUT_MAX-ATTEMPTS': '3',
            'INPUT_RETRY-WAIT-SECONDS': '0',
            ACTIONS_RESULTS_URL: server.baseUrl,
            ACTIONS_RUNTIME_TOKEN: makeRuntimeToken(),
          },
        }),
      (err) => err instanceof UploadError && err.status === 403 && err.retryable === false,
    );
    assert.equal(createCalls, 1);

    createCalls = 0;
    statusToReturn = 409;
    await assert.rejects(
      () =>
        runAction({
          cwd: ws.dir,
          log: () => {},
          maxJitterMs: 0,
          env: {
            INPUT_NAME: 'fixed-name-artifact',
            INPUT_PATH: 'a.txt',
            'INPUT_MAX-ATTEMPTS': '3',
            'INPUT_RETRY-WAIT-SECONDS': '0',
            'INPUT_FRESH-NAME-ON-RETRY': 'false',
            ACTIONS_RESULTS_URL: server.baseUrl,
            ACTIONS_RUNTIME_TOKEN: makeRuntimeToken(),
          },
        }),
      (err) => err instanceof UploadError && err.status === 409 && err.retryable === false,
    );
    assert.equal(createCalls, 1);

    // 409 retries with a fresh UUID when fresh-name-on-retry is enabled.
    const seen409Names = [];
    const conflictServer = await startMockServer((req, res, body) => {
      const url = new URL(req.url, 'http://127.0.0.1');
      if (url.pathname.endsWith('/CreateArtifact')) {
        const reqJson = JSON.parse(body.toString('utf8'));
        seen409Names.push(reqJson.name);
        if (seen409Names.length === 1) {
          res.writeHead(409, { 'Content-Type': 'application/json' });
          res.end(JSON.stringify({ msg: 'artifact already exists' }));
          return;
        }
        res.writeHead(200, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ ok: true, signed_upload_url: `${conflictServer.baseUrl}/blob` }));
        return;
      }
      if (url.pathname === '/blob') {
        res.writeHead(201);
        res.end();
        return;
      }
      if (url.pathname.endsWith('/FinalizeArtifact')) {
        res.writeHead(200, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ ok: true, artifact_id: '909' }));
        return;
      }
      res.writeHead(404);
      res.end();
    });
    try {
      const res409 = await runAction({
        cwd: ws.dir,
        log: () => {},
        maxJitterMs: 0,
        env: {
          INPUT_NAME: 'result-job-11111111-2222-3333-4444-555555555555',
          INPUT_PATH: 'a.txt',
          'INPUT_MAX-ATTEMPTS': '3',
          'INPUT_RETRY-WAIT-SECONDS': '0',
          'INPUT_FRESH-NAME-ON-RETRY': 'true',
          ACTIONS_RESULTS_URL: conflictServer.baseUrl,
          ACTIONS_RUNTIME_TOKEN: makeRuntimeToken(),
        },
      });
      assert.equal(res409.attempts, 2);
      assert.equal(seen409Names.length, 2);
      assert.notEqual(seen409Names[0], seen409Names[1]);
      assert.match(seen409Names[1], UUID_SUFFIX_RE);
    } finally {
      await conflictServer.close();
    }
  } finally {
    await server.close();
    ws.cleanup();
  }
});

test('if-no-files-found handles warn, ignore, and error', async () => {
  const ws = makeTempWorkspace();
  try {
    const warnLogs = [];
    const warnResult = await runAction({
      cwd: ws.dir,
      log: (line) => warnLogs.push(line),
      env: {
        INPUT_NAME: 'missing',
        INPUT_PATH: 'does-not-exist.json',
        'INPUT_IF-NO-FILES-FOUND': 'warn',
      },
    });
    assert.equal(warnResult.uploaded, false);
    assert.ok(warnLogs.some((line) => line.startsWith('::warning::')));

    const ignoreLogs = [];
    const ignoreResult = await runAction({
      cwd: ws.dir,
      log: (line) => ignoreLogs.push(line),
      env: {
        INPUT_NAME: 'missing',
        INPUT_PATH: 'does-not-exist.json',
        'INPUT_IF-NO-FILES-FOUND': 'ignore',
      },
    });
    assert.equal(ignoreResult.uploaded, false);
    assert.ok(!ignoreLogs.some((line) => line.startsWith('::warning::')));

    await assert.rejects(
      () =>
        runAction({
          cwd: ws.dir,
          log: () => {},
          env: {
            INPUT_NAME: 'missing',
            INPUT_PATH: 'does-not-exist.json',
            'INPUT_IF-NO-FILES-FOUND': 'error',
          },
        }),
      /No files were found/,
    );
  } finally {
    ws.cleanup();
  }
});

test('helper parsing and retry name generation handle edge cases', () => {
  const withUuid = 'result-test-12345678-1234-1234-1234-123456789abc';
  assert.equal(nameForAttempt(withUuid, 1, true), withUuid);
  const rotated = nameForAttempt(withUuid, 2, true);
  assert.notEqual(rotated, withUuid);
  assert.match(rotated, /^result-test-[0-9a-f-]{36}$/i);

  const withoutUuid = 'subunit-report.html';
  const appended = nameForAttempt(withoutUuid, 2, true);
  assert.match(appended, /^subunit-report\.html-[0-9a-f-]{36}$/i);
  assert.equal(nameForAttempt(withoutUuid, 2, false), withoutUuid);

  const ids = parseBackendIds(makeRuntimeToken('r1', 'j2'));
  assert.deepEqual(ids, { workflowRunBackendId: 'r1', workflowJobRunBackendId: 'j2' });

  const warnLogs = [];
  const parsed = parseInputs(
    {
      INPUT_NAME: 'ok',
      INPUT_PATH: 'file.txt',
      'INPUT_RETENTION-DAYS': '90',
      GITHUB_RETENTION_DAYS: '30',
    },
    (line) => warnLogs.push(line),
  );
  assert.equal(parsed.retentionDays, 30);
  assert.ok(warnLogs.some((line) => line.startsWith('::warning::')));
});

test('CLI entrypoint exits cleanly on warn and nonzero on error', () => {
  const ws = makeTempWorkspace();
  const scriptPath = path.resolve(path.dirname(new URL(import.meta.url).pathname), 'index.mjs');
  try {
    const warnOut = execFileSync(process.execPath, [scriptPath], {
      cwd: ws.dir,
      encoding: 'utf8',
      env: {
        ...process.env,
        INPUT_NAME: 'cli-test',
        INPUT_PATH: 'missing.json',
        'INPUT_IF-NO-FILES-FOUND': 'warn',
      },
    });
    assert.match(warnOut, /^::warning::No files were found/m);

    assert.throws(
      () =>
        execFileSync(process.execPath, [scriptPath], {
          cwd: ws.dir,
          encoding: 'utf8',
          env: {
            ...process.env,
            INPUT_NAME: 'cli-test',
            INPUT_PATH: 'missing.json',
            'INPUT_IF-NO-FILES-FOUND': 'error',
          },
        }),
      (err) => err.status === 1 && /::error::No files were found/.test(err.stdout || ''),
    );
  } finally {
    ws.cleanup();
  }
});
