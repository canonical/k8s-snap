/*
 * Copyright 2026 Canonical, Ltd.
 *
 * The CI failures site. Everything runs in the browser: sql.js loads
 * explore.db (the whole metrics store) and every chart and table is a SQL
 * query against it. Each card links its query to the SQL page, so anything
 * shown here can be changed and re-run.
 *
 * Text from the store (log excerpts, test names) is untrusted: it is only
 * ever inserted with textContent, and only github.com URLs become links.
 */
"use strict";

const KINDS = {
  "product.bug": ["Product bug", "#e5534b"],
  "test.bug": ["Test bug", "#f0883e"],
  unknown: ["Unclassified", "#8b949e"],
  "external.dependency": ["External service", "#a371f7"],
  "infra.provisioning": ["Provisioning", "#539bf5"],
  "infra.runner": ["Runner", "#39c5cf"],
  "ci.config": ["CI config", "#57ab5a"],
};
const NO_RULE = "_none";
const S = { db: null, meta: {}, repo: "" };
const app = document.getElementById("app");

// ---------------------------------------------------------------- data

function q(sql, params = {}) {
  const stmt = S.db.prepare(sql);
  try {
    stmt.bind(params);
    const rows = [];
    while (stmt.step()) rows.push(stmt.getAsObject());
    return rows;
  } finally {
    stmt.free();
  }
}

function one(sql, params) {
  return q(sql, params)[0] || {};
}

function literal(value) {
  if (value === null || value === undefined) return "NULL";
  if (typeof value === "number") return String(value);
  return "'" + String(value).replace(/'/g, "''") + "'";
}

// The SQL page gets queries with their parameters written in, so they run as-is.
function inline(sql, params = {}) {
  return sql.replace(/\$(\w+)/g, (match, name) =>
    "$" + name in params ? literal(params["$" + name]) : match,
  );
}

const T = () => ({ $t: S.meta.data_through });

// ---------------------------------------------------------------- DOM

function h(tag, attrs, ...kids) {
  const el = document.createElement(tag);
  for (const [key, value] of Object.entries(attrs || {})) {
    if (value === null || value === undefined || value === false) continue;
    if (key === "class") el.className = value;
    else if (key.startsWith("on")) el.addEventListener(key.slice(2), value);
    else el.setAttribute(key, value);
  }
  for (const kid of kids.flat(Infinity)) {
    if (kid === null || kid === undefined || kid === false) continue;
    el.append(kid instanceof Node ? kid : String(kid));
  }
  return el;
}

function safeUrl(url) {
  return /^https:\/\/github\.com\/[\w./?=&#%-]+$/.test(url || "") ? url : null;
}

function ext(url, text) {
  const safe = safeUrl(url);
  return safe ? h("a", { href: safe, target: "_blank", rel: "noopener" }, text) : text;
}

function kindName(kind) {
  return (KINDS[kind] || [kind || "Unclassified"])[0];
}

function kindBadge(kind) {
  const [name, colour] = KINDS[kind] || [kind || "?", "#768390"];
  return h("span", { class: "badge", style: `background:${colour}` }, name);
}

function causeName(rule) {
  if (!rule) return "No rule yet";
  const words = rule.split(/[-.]/);
  if (["infra", "external", "ci", "product", "test"].includes(words[0])) words.shift();
  return words.join(" ") || rule;
}

function causeLink(rule) {
  return h("a", { href: `#/cause/${encodeURIComponent(rule || NO_RULE)}` }, causeName(rule));
}

function sigLink(id) {
  return id ? h("a", { href: `#/signature/${encodeURIComponent(id)}` }, h("code", {}, id)) : "–";
}

function shortTest(nodeid) {
  if (!nodeid) return "(not a test)";
  const [file, name] = nodeid.split("::");
  return name ? `${name} (${file.replace(/^tests\//, "")})` : nodeid;
}

function testLink(nodeid) {
  return nodeid ? h("a", { href: `#/test/${encodeURIComponent(nodeid)}` }, shortTest(nodeid)) : "(not a test)";
}

function issueLink(number, state) {
  const label = `#${number}` + (state && state !== "open" ? ` (${state})` : "");
  return h("a", { href: `#/issue/${Number(number)}` }, label);
}

function githubIssue(number, text) {
  return ext(`https://github.com/${S.repo}/issues/${Number(number)}`, text || `#${number} on GitHub`);
}

function issueLinks(csv) {
  if (!csv) return "–";
  const parts = String(csv).split(",").filter(Boolean);
  return parts.flatMap((n, i) => (i ? [", ", issueLink(n)] : [issueLink(n)]));
}

function day(iso) {
  return iso ? String(iso).slice(0, 10) : "–";
}

function fmt(n) {
  return n === null || n === undefined ? "–" : Number(n).toLocaleString("en");
}

// ---------------------------------------------------------------- components

function card(title, hint, ...body) {
  return h(
    "section",
    { class: "card" },
    h("div", { class: "card-head" }, h("h2", {}, title), h("span", { class: "hint" }, hint)),
    body,
  );
}

function sqlLink(sql, params) {
  return h("a", { href: "#/sql?q=" + encodeURIComponent(inline(sql, params).trim()) }, "SQL");
}

function kpis(items) {
  return h(
    "div",
    { class: "kpis" },
    items.map(([label, value, delta]) =>
      h("div", { class: "kpi" }, h("div", { class: "value" }, value), h("div", { class: "label" }, label), delta || null),
    ),
  );
}

function delta(now, before, unit = "", lowerIsBetter = true) {
  if (now === null || before === null || now === undefined || before === undefined) return null;
  const diff = Math.round((now - before) * 10) / 10;
  if (diff === 0) return h("div", { class: "delta muted" }, "no change vs previous 30 days");
  const good = lowerIsBetter ? diff < 0 : diff > 0;
  return h(
    "div",
    { class: `delta ${good ? "down" : "up"}` },
    `${diff > 0 ? "+" : ""}${fmt(diff)}${unit} vs previous 30 days`,
  );
}

function vegaConfig() {
  const dark = matchMedia("(prefers-color-scheme: dark)").matches;
  const fg = dark ? "#e6edf3" : "#1f2328";
  const grid = dark ? "#30363d" : "#e1e4e8";
  return {
    background: null,
    view: { stroke: null },
    axis: { labelColor: fg, titleColor: fg, gridColor: grid, domainColor: grid, tickColor: grid },
    axisTemporal: { format: "%b %d" },
    // Below the plot, so a narrow card keeps its width for the data.
    legend: { labelColor: fg, titleColor: fg, orient: "bottom", direction: "horizontal", columns: 4, labelLimit: 220 },
    font: "-apple-system, BlinkMacSystemFont, Segoe UI, Ubuntu, sans-serif",
  };
}

// Data is at most daily, so a temporal x axis never ticks more than once a
// day; otherwise a short span labels the same date several times.
function dailyTicks(spec) {
  for (const part of [spec, ...(spec.layer || [])]) {
    const x = part.encoding && part.encoding.x;
    if (x && x.type === "temporal" && x.title !== undefined) {
      x.axis = { tickMinStep: 86400000, ...(x.axis || {}) };
    }
  }
}

function kindScale() {
  const kinds = Object.keys(KINDS);
  return { domain: kinds.map((k) => KINDS[k][0]), range: kinds.map((k) => KINDS[k][1]) };
}

function chartCard(title, hint, sql, params, spec, options = {}) {
  let data = q(sql, params);
  if (options.map) data = data.map(options.map);
  if (options.transform) data = options.transform(data);
  const target = h("div", { class: "chart" });
  const node = card(title, [hint, hint ? " · " : "", sqlLink(sql, params)], target);
  if (!data.length) {
    target.append(h("p", { class: "muted" }, "No data yet."));
    return node;
  }
  dailyTicks(spec);
  const full = {
    $schema: "https://vega.github.io/schema/vega-lite/v6.json",
    width: "container",
    height: options.height || 240,
    data: { values: data },
    config: vegaConfig(),
    ...spec,
  };
  // Embed once the card is in the page, so "container" has a width.
  requestAnimationFrame(() =>
    vegaEmbed(target, full, { actions: { export: true, source: false, compiled: false, editor: false }, renderer: "svg" })
      .then((result) => {
        if (options.onClick) {
          result.view.addEventListener("click", (_event, item) => {
            if (item && item.datum) options.onClick(item.datum);
          });
        }
      })
      .catch((error) => target.append(h("p", { class: "error" }, String(error)))),
  );
  return node;
}

function table(columns, rows, options = {}) {
  const body = h("tbody");
  let sortKey = null;
  let ascending = false;
  let limit = options.limit || 10;
  const more = h("button", {
    onclick: () => {
      limit = rows.length;
      more.remove();
      render();
    },
  });
  const render = () => {
    body.replaceChildren(
      ...rows.slice(0, limit).map((row) =>
        h(
          "tr",
          {},
          columns.map((col) =>
            h(
              "td",
              { class: col.num ? "num" : col.wrap ? "wrap" : null, title: col.title ? col.title(row) : null },
              col.render ? col.render(row) : fmtCell(row[col.key], col),
            ),
          ),
        ),
      ),
    );
  };
  const head = h(
    "tr",
    {},
    columns.map((col) =>
      h(
        "th",
        {
          class: col.num ? "num" : null,
          onclick: () => {
            ascending = sortKey === col.key ? !ascending : !col.num;
            sortKey = col.key;
            rows.sort((a, b) => compare(a[col.key], b[col.key]) * (ascending ? 1 : -1));
            render();
          },
        },
        col.label,
      ),
    ),
  );
  render();
  const wrap = h("div", { class: "table-wrap" }, h("table", {}, h("thead", {}, head), body));
  if (rows.length > limit) {
    more.textContent = `Show all ${fmt(rows.length)} rows`;
    wrap.append(more);
  }
  return wrap;
}

function fmtCell(value, col) {
  if (value === null || value === undefined || value === "") return "–";
  return col.num ? fmt(value) : String(value);
}

function compare(a, b) {
  if (a === b) return 0;
  if (a === null || a === undefined) return -1;
  if (b === null || b === undefined) return 1;
  return typeof a === "number" && typeof b === "number" ? a - b : String(a).localeCompare(String(b));
}

function tableCard(title, hint, sql, params, columns, options = {}) {
  const rows = q(sql, params);
  return card(
    title,
    [hint, hint ? " · " : "", `${fmt(rows.length)} rows · `, sqlLink(sql, params)],
    rows.length ? table(columns, rows, options) : h("p", { class: "muted" }, options.empty || "Nothing here."),
  );
}

function filterBox(placeholder, onInput) {
  return h("input", { type: "search", placeholder, oninput: (e) => onInput(e.target.value.toLowerCase()) });
}

// Common columns.
const COL = {
  cause: { label: "Cause", key: "rule_id", render: (r) => causeLink(r.rule_id) },
  kind: { label: "Kind", key: "failure_class", render: (r) => kindBadge(r.failure_class) },
  jobs: { label: "Failed jobs", key: "jobs", num: true },
  runs: { label: "Runs", key: "runs", num: true },
  tests: { label: "Tests", key: "tests", num: true },
  first: { label: "First seen", key: "first_seen", render: (r) => day(r.first_seen) },
  last: { label: "Last seen", key: "last_seen", render: (r) => day(r.last_seen) },
  issues: { label: "Issues", key: "issues", render: (r) => issueLinks(r.issues) },
  test: { label: "Test", key: "test", render: (r) => testLink(r.test) },
  signature: { label: "Signature", key: "signature_id", render: (r) => sigLink(r.signature_id) },
  headline: { label: "What fails", key: "headline", wrap: true, title: (r) => r.headline || "" },
  job: { label: "Job", key: "html_url", render: (r) => ext(r.html_url, "log") },
  config: { label: "Config", key: "config" },
  day: { label: "Day", key: "day", render: (r) => day(r.day) },
};

// ---------------------------------------------------------------- shared SQL

const CAUSES_SQL = `
SELECT f.rule_id, MIN(f.failure_class) AS failure_class, COUNT(*) AS jobs,
       COUNT(DISTINCT f.run_id) AS runs, COUNT(DISTINCT f.test) AS tests,
       COUNT(DISTINCT f.signature_id) AS signatures,
       (SELECT MIN(day) FROM v_failures g WHERE g.rule_id IS f.rule_id) AS first_seen,
       MAX(f.day) AS last_seen,
       (SELECT group_concat(issue_number) FROM v_issues i
        WHERE i.issue_state = 'open' AND i.rule_id IS f.rule_id) AS issues
FROM v_failures f
WHERE f.day > date($t, '-' || $days || ' days')
GROUP BY f.rule_id
ORDER BY jobs DESC`;

const CLASSIFIED_SHARE_SQL = `
SELECT day, ROUND(100.0 * SUM(failure_class <> 'unknown') / COUNT(*), 1) AS classified,
       COUNT(*) AS jobs
FROM v_failures
GROUP BY day
ORDER BY day`;

function classifiedShareChart() {
  return chartCard(
    "How much the classifier explains",
    "share of each day's failed jobs with a known cause",
    CLASSIFIED_SHARE_SQL,
    {},
    {
      mark: { type: "bar", color: "#57ab5a", tooltip: true },
      encoding: {
        x: { field: "day", type: "temporal", title: null },
        y: { field: "classified", type: "quantitative", title: "% classified", scale: { domain: [0, 100] } },
        tooltip: [
          { field: "day", type: "temporal" },
          { field: "classified", title: "% classified" },
          { field: "jobs", title: "failed jobs" },
        ],
      },
    },
  );
}

function perDayByKindChart(where, params, title, hint) {
  const sql = `
SELECT day, failure_class, COUNT(*) AS jobs
FROM v_failures
${where}
GROUP BY day, failure_class
ORDER BY day`;
  return chartCard(
    title,
    hint,
    sql,
    params,
    {
      mark: { type: "bar", tooltip: true },
      encoding: {
        x: { field: "day", type: "temporal", title: null },
        y: { field: "jobs", type: "quantitative", aggregate: "sum", title: "failed jobs" },
        color: { field: "kind", type: "nominal", title: "Kind", scale: kindScale() },
        tooltip: [
          { field: "day", type: "temporal" },
          { field: "kind" },
          { field: "jobs", aggregate: "sum", title: "failed jobs" },
        ],
      },
    },
    { map: (r) => ({ ...r, kind: kindName(r.failure_class) }) },
  );
}

function perDayByFieldChart(field, title, where, params, hint) {
  const sql = `
SELECT day, COALESCE(${field}, '(none)') AS ${field}, COUNT(*) AS jobs
FROM v_failures
${where}
GROUP BY day, ${field}
ORDER BY day`;
  return chartCard(title, hint, sql, params, {
    mark: { type: "bar", tooltip: true },
    encoding: {
      x: { field: "day", type: "temporal", title: null },
      y: { field: "jobs", type: "quantitative", aggregate: "sum", title: "failed jobs" },
      color: { field, type: "nominal", title: field },
    },
  });
}


// ---------------------------------------------------------------- where it fails
//
// Only failed jobs are stored, so "only on 22.04" needs a denominator:
// v_exposure says which matrix configs ran tests in each run. A value is
// compared over the runs since the failure first appeared.

const DIMENSIONS = [
  ["ubuntu", "Ubuntu"],
  ["track", "Kubernetes track"],
  ["risk", "Channel risk"],
  ["arch", "Architecture"],
  ["substrate", "Substrate"],
];
const VERSIONED = new Set(["ubuntu", "track"]);

function compareValues(a, b) {
  const rank = (v) => (v === "latest" ? [Infinity] : /^\d+(\.\d+)*$/.test(v) ? v.split(".").map(Number) : null);
  const ra = rank(String(a));
  const rb = rank(String(b));
  if (ra && rb) {
    for (let i = 0; i < Math.max(ra.length, rb.length); i++) {
      const d = (ra[i] ?? 0) - (rb[i] ?? 0);
      if (d) return d;
    }
    return 0;
  }
  return String(a).localeCompare(String(b));
}

// Consecutive versions collapse into ranges: 1.32, 1.33, 1.34, 1.35 -> 1.32–1.35.
function formatValues(dim, values, ordered) {
  const chosen = new Set(values);
  if (!VERSIONED.has(dim)) return [...chosen].sort(compareValues).join(", ");
  const parts = [];
  let run = [];
  const flush = () => {
    if (run.length >= 3) parts.push(`${run[0]}–${run[run.length - 1]}`);
    else parts.push(...run);
    run = [];
  };
  for (const value of ordered) {
    if (chosen.has(value)) run.push(value);
    else flush();
  }
  flush();
  for (const value of [...chosen].sort(compareValues)) if (!ordered.includes(value)) parts.push(value);
  return parts.join(", ");
}

function exposureSql(dim, cond) {
  return `
WITH f AS (SELECT * FROM v_failures WHERE ${cond}),
tested AS (
  SELECT ${dim} AS value, COUNT(DISTINCT run_id) AS runs_tested
  FROM v_exposure
  WHERE ${dim} IS NOT NULL AND completed_at >= (SELECT MIN(completed_at) FROM f)
  GROUP BY 1
),
failed AS (
  SELECT ${dim} AS value, COUNT(DISTINCT run_id) AS runs_failed, COUNT(*) AS jobs
  FROM f WHERE ${dim} IS NOT NULL GROUP BY 1
)
SELECT value, runs_tested, COALESCE(runs_failed, 0) AS runs_failed, COALESCE(jobs, 0) AS jobs
FROM tested LEFT JOIN failed USING (value)
UNION ALL
SELECT value, 0, runs_failed, jobs FROM failed WHERE value NOT IN (SELECT value FROM tested)`;
}

function finding(dim, label, rows) {
  const ordered = rows.filter((r) => r.runs_tested > 0).map((r) => r.value).sort(compareValues);
  const hit = rows.filter((r) => r.runs_failed > 0);
  // A value that ran only once proves little either way.
  const clean = rows.filter((r) => r.runs_failed === 0 && r.runs_tested >= 2);
  if (!hit.length) return null;
  const names = (rs) => formatValues(dim, rs.map((r) => r.value), ordered);
  const head = h("strong", {}, `${label}: `);
  if (!clean.length) {
    if (hit.length > 1) return h("li", {}, head, `all of ${names(hit)}`);
    const rare = rows.filter((r) => r.runs_failed === 0 && r.runs_tested > 0);
    return h(
      "li",
      {},
      head,
      names(hit),
      rare.length ? ` (${names(rare)} ran too rarely to compare)` : ", the only one tested",
    );
  }
  const runs = Math.min(...clean.map((r) => r.runs_tested));
  return h(
    "li",
    { class: "narrow" },
    head,
    "only ",
    h("strong", {}, names(hit)),
    ` — never on ${names(clean)}, which ran in at least ${runs} runs since it first failed`,
  );
}

function rateBar(row) {
  const rate = row.runs_tested ? Math.min(100, Math.round((100 * row.runs_failed) / row.runs_tested)) : null;
  if (rate === null) return h("span", { class: "muted" }, "not in matrix");
  return h("div", { class: "rate" }, h("span", { style: `width:${rate}%` }), h("em", {}, `${rate}%`));
}

function dimensionTable(dim, label, cond, params) {
  const sql = exposureSql(dim, cond);
  const rows = q(sql, params).sort((a, b) => compareValues(a.value, b.value));
  return {
    rows,
    node: h(
      "div",
      { class: "dimension" },
      h("div", { class: "card-head" }, h("h3", {}, label), h("span", { class: "hint" }, sqlLink(sql, params))),
      table(
        [
          { label: "Value", key: "value" },
          { label: "Failed / tested runs", key: "runs_failed", num: true, render: (r) => `${r.runs_failed} / ${r.runs_tested || "–"}` },
          { label: "Hit rate", key: "runs_tested", render: rateBar },
          { label: "Jobs", key: "jobs", num: true },
        ],
        rows,
        { limit: 50 },
      ),
    ),
  };
}

function matrixChart(rowDim, rowLabel, colDim, colLabel, cond, params) {
  const sql = `
WITH f AS (SELECT * FROM v_failures WHERE ${cond}),
tested AS (
  SELECT ${rowDim} AS r, ${colDim} AS c, COUNT(DISTINCT run_id) AS runs_tested
  FROM v_exposure
  WHERE ${rowDim} IS NOT NULL AND ${colDim} IS NOT NULL
    AND completed_at >= (SELECT MIN(completed_at) FROM f)
  GROUP BY 1, 2
),
failed AS (
  SELECT ${rowDim} AS r, ${colDim} AS c, COUNT(DISTINCT run_id) AS runs_failed, COUNT(*) AS jobs
  FROM f GROUP BY 1, 2
)
SELECT t.r AS ${rowDim}, t.c AS ${colDim}, t.runs_tested,
       COALESCE(fl.runs_failed, 0) AS runs_failed, COALESCE(fl.jobs, 0) AS jobs,
       MIN(100, ROUND(100.0 * COALESCE(fl.runs_failed, 0) / t.runs_tested, 1)) AS hit_rate
FROM tested t LEFT JOIN failed fl ON fl.r = t.r AND fl.c = t.c`;
  const rows = q(sql, params);
  const order = (dim) => [...new Set(rows.map((r) => r[dim]))].sort(compareValues);
  const top = Math.max(25, ...rows.map((r) => r.hit_rate || 0));
  const dark = matchMedia("(prefers-color-scheme: dark)").matches;
  return chartCard(
    `${rowLabel} × ${colLabel}`,
    "share of runs it failed in; cell text is failed / tested runs",
    sql,
    params,
    {
      encoding: {
        x: { field: colDim, type: "ordinal", title: colLabel, sort: order(colDim), axis: { labelAngle: 0 } },
        y: { field: rowDim, type: "ordinal", title: rowLabel, sort: order(rowDim) },
      },
      layer: [
        {
          mark: { type: "rect", tooltip: true, stroke: "#8b949e", strokeWidth: 0.5 },
          encoding: {
            // Tested but never failed is neutral, not the pale end of the scale.
            color: {
              condition: { test: "datum.runs_failed === 0", value: dark ? "#21262d" : "#eef1f4" },
              field: "hit_rate",
              type: "quantitative",
              title: "% of runs",
              scale: { domain: [0, top], scheme: "orangered" },
            },
            tooltip: [
              { field: rowDim, title: rowLabel },
              { field: colDim, title: colLabel },
              { field: "runs_failed", title: "runs it failed in" },
              { field: "runs_tested", title: "runs that tested it" },
              { field: "jobs", title: "failed jobs" },
            ],
          },
        },
        {
          mark: { type: "text", fontSize: 11 },
          encoding: {
            text: { field: "label" },
            color: {
              condition: [
                { test: "datum.runs_failed === 0", value: dark ? "#9198a1" : "#59636e" },
                { test: `datum.hit_rate > ${top / 2}`, value: "#ffffff" },
              ],
              value: "#1f2328",
            },
          },
        },
      ],
    },
    { height: Math.max(80, 34 * order(rowDim).length), map: (r) => ({ ...r, label: `${r.runs_failed}/${r.runs_tested}` }) },
  );
}

// "Where it fails" for any slice of v_failures: findings, per-dimension
// tables and two matrices.
function whereItFails(cond, params) {
  const tables = DIMENSIONS.map(([dim, label]) => ({ dim, label, ...dimensionTable(dim, label, cond, params) }));
  const findings = tables.map((t) => finding(t.dim, t.label, t.rows)).filter(Boolean);
  const narrow = findings.filter((f) => f.classList.contains("narrow"));
  const runs = one(`SELECT COUNT(DISTINCT run_id) AS n FROM v_failures WHERE ${cond}`, params).n;
  const thin =
    narrow.length && runs < 3
      ? h(
          "p",
          { class: "muted" },
          `It failed in only ${runs} run${runs === 1 ? "" : "s"}, so read these as hints: one bad night can touch a few tracks by chance.`,
        )
      : null;
  return [
    card(
      "Where it fails",
      "compared with where the tests ran, since it first failed",
      findings.length
        ? h(
            "div",
            {},
            h("p", {}, narrow.length ? h("strong", {}, "It is specific to part of the matrix:") : "It is not specific to any part of the matrix:"),
            h("ul", { class: "findings" }, narrow.length ? [...narrow, ...findings.filter((f) => !narrow.includes(f))] : findings),
            thin,
          )
        : h("p", { class: "muted" }, "None of these failures ran in a matrix config, so there is nothing to compare."),
      h("div", { class: "dimensions" }, tables.map((t) => t.node)),
    ),
    h(
      "div",
      { class: "grid" },
      matrixChart("ubuntu", "Ubuntu", "track", "Kubernetes track", cond, params),
      matrixChart("arch", "Architecture", "track", "Kubernetes track", cond, params),
    ),
  ];
}

// ---------------------------------------------------------------- pages

function overview() {
  const k = one(
    `
SELECT
  (SELECT COUNT(*) FROM v_failures WHERE day > date($t, '-30 days')) AS failed_now,
  (SELECT COUNT(*) FROM v_failures
   WHERE day > date($t, '-60 days') AND day <= date($t, '-30 days')) AS failed_before,
  (SELECT ROUND(100.0 * SUM(jobs_failure) / SUM(jobs_total), 2) FROM v_runs
   WHERE day > date($t, '-30 days')) AS rate_now,
  (SELECT ROUND(100.0 * SUM(jobs_failure) / SUM(jobs_total), 2) FROM v_runs
   WHERE day > date($t, '-60 days') AND day <= date($t, '-30 days')) AS rate_before,
  (SELECT ROUND(100.0 * SUM(failure_class <> 'unknown') / COUNT(*), 1) FROM v_failures
   WHERE day > date($t, '-30 days')) AS classified_now,
  (SELECT ROUND(100.0 * SUM(failure_class <> 'unknown') / COUNT(*), 1) FROM v_failures
   WHERE day > date($t, '-60 days') AND day <= date($t, '-30 days')) AS classified_before,
  (SELECT COUNT(*) FROM v_issues WHERE issue_state = 'open') AS open_issues,
  (SELECT COUNT(DISTINCT COALESCE(rule_id, '')) FROM v_failures
   WHERE day > date($t, '-30 days')) AS causes`,
    T(),
  );
  app.append(
    h("h1", {}, "How is CI doing?"),
    h(
      "p",
      { class: "lede" },
      "Every failed job in the Nightly and Weekly runs is fingerprinted from its log, grouped with identical failures, " +
        "and given a cause by the rule pack. The numbers below cover the last 30 days of data. Click a cause, test " +
        "or signature to drill down; every card's SQL link opens its query.",
    ),
    kpis([
      ["failed jobs, last 30 days", fmt(k.failed_now), delta(k.failed_now, k.failed_before)],
      ["of all CI jobs failed", k.rate_now === null ? "–" : `${k.rate_now}%`, delta(k.rate_now, k.rate_before, " pp")],
      ["of failures have a known cause", k.classified_now === null ? "–" : `${k.classified_now}%`, delta(k.classified_now, k.classified_before, " pp", false)],
      ["distinct causes", fmt(k.causes)],
      ["open CI issues", h("a", { href: "#/issues" }, fmt(k.open_issues))],
    ]),
    h(
      "div",
      { class: "grid" },
      perDayByKindChart("", {}, "Failed jobs per day, by kind", "all data"),
      chartCard(
        "Failure rate per run",
        "failed jobs ÷ all jobs in the run",
        `
SELECT completed_at, workflow, failure_rate, jobs_failure, jobs_total, run_id
FROM v_runs
ORDER BY completed_at`,
        {},
        {
          mark: { type: "point", filled: true, size: 70 },
          encoding: {
            x: { field: "completed_at", type: "temporal", title: null },
            y: { field: "failure_rate", type: "quantitative", title: "% of jobs failed" },
            color: { field: "workflow", type: "nominal", title: "Workflow" },
            tooltip: [
              { field: "completed_at", type: "temporal", title: "finished", format: "%Y-%m-%d %H:%M" },
              { field: "workflow" },
              { field: "jobs_failure", title: "failed" },
              { field: "jobs_total", title: "jobs" },
              { field: "failure_rate", title: "% failed" },
            ],
          },
        },
        {
          onClick: (d) =>
            d.run_id && window.open(`https://github.com/${S.repo}/actions/runs/${Number(d.run_id)}`, "_blank", "noopener"),
        },
      ),
    ),
    tableCard(
      "Top causes, last 30 days",
      "one cause can span many tests and signatures",
      CAUSES_SQL + "\nLIMIT 15",
      { ...T(), $days: 30 },
      [COL.cause, COL.kind, COL.jobs, COL.runs, COL.tests, COL.first, COL.last, COL.issues],
      { limit: 15 },
    ),
    tableCard(
      "New in the last 7 days",
      "signatures never seen before this week",
      `
SELECT f.signature_id, MIN(f.rule_id) AS rule_id, MIN(f.failure_class) AS failure_class,
       COUNT(*) AS jobs, COUNT(DISTINCT f.test) AS tests, MIN(f.day) AS first_seen,
       MAX(f.day) AS last_seen, hl.headline
FROM v_failures f
LEFT JOIN signature_headlines hl USING (signature_id)
WHERE f.signature_id IS NOT NULL
GROUP BY f.signature_id
HAVING MIN(f.day) > date($t, '-7 days')
ORDER BY jobs DESC`,
      T(),
      [COL.signature, COL.cause, COL.kind, COL.jobs, COL.tests, COL.first, COL.headline],
      { empty: "Nothing new this week." },
    ),
    classifiedShareChart(),
  );
}

function causes(params) {
  const days = Number(params.get("days") || 0) || 36500;
  const rows = q(CAUSES_SQL, { ...T(), $days: days });
  const body = h("div");
  const draw = (needle) =>
    body.replaceChildren(
      table(
        [COL.cause, { label: "Rule", key: "rule_id", render: (r) => (r.rule_id ? h("code", {}, r.rule_id) : "–") }, COL.kind, COL.jobs, COL.runs, COL.tests, { label: "Signatures", key: "signatures", num: true }, COL.first, COL.last, COL.issues],
        rows.filter((r) => !needle || `${causeName(r.rule_id)} ${r.rule_id || ""} ${kindName(r.failure_class)}`.toLowerCase().includes(needle)),
        { limit: 500 },
      ),
    );
  draw("");
  app.append(
    h("h1", {}, "Causes"),
    h("p", { class: "lede" }, "A cause is the rule that explained a failure. \"No rule yet\" collects everything the rule pack does not cover."),
    h(
      "div",
      { class: "toolbar" },
      filterBox("Filter causes…", draw),
      ["30", "90", "0"].map((d) => h("a", { href: `#/causes?days=${d}` }, d === "0" ? "all time" : `last ${d} days`)),
    ),
    card("All causes", [sqlLink(CAUSES_SQL, { ...T(), $days: days })], body),
  );
}

function cause(id) {
  const rule = id === NO_RULE ? null : id;
  const p = { $rule: rule };
  const where = "WHERE rule_id IS $rule";
  const info = rule ? one("SELECT * FROM rules WHERE rule_id = $rule", p) : {};
  const router = rule && !info.rule_id ? one("SELECT * FROM router_rules WHERE router_rule_id = $rule", p) : {};
  const k = one(
    `SELECT COUNT(*) AS jobs, COUNT(DISTINCT run_id) AS runs, COUNT(DISTINCT test) AS tests,
            COUNT(DISTINCT signature_id) AS signatures, MIN(day) AS first_seen, MAX(day) AS last_seen,
            MIN(failure_class) AS failure_class
     FROM v_failures ${where}`,
    p,
  );
  const issues = q("SELECT issue_number, issue_state FROM v_issues WHERE rule_id IS $rule ORDER BY issue_number", p);
  app.append(
    h("h1", {}, causeName(rule), " ", kindBadge(info.failure_class || router.failure_class || k.failure_class)),
    h(
      "p",
      { class: "lede" },
      rule ? ["Rule ", h("code", {}, rule), info.position ? ` (#${info.position} in the rule pack, confidence ${info.confidence})` : router.router_rule_id ? " (step-name router)" : ""] : "Failures no rule explains yet. The weekly AI rule proposer drafts rules for the biggest of these.",
    ),
    info.notes ? card("Why this kind", "", h("p", {}, info.notes), info.excerpt_pattern ? h("p", {}, "Matches: ", h("code", {}, info.excerpt_pattern)) : null) : null,
    kpis([
      ["failed jobs", fmt(k.jobs)],
      ["runs", fmt(k.runs)],
      ["tests", fmt(k.tests)],
      ["signatures", fmt(k.signatures)],
      ["first seen", day(k.first_seen)],
      ["last seen", day(k.last_seen)],
      ["issues", issues.length ? issues.flatMap((i, n) => (n ? [", ", issueLink(i.issue_number, i.issue_state)] : [issueLink(i.issue_number, i.issue_state)])) : "none"],
    ]),
    perDayByFieldChart("ubuntu", "Failed jobs per day, by Ubuntu release", where, p, "is it getting better?"),
    ...whereItFails("rule_id IS $rule", p),
    tableCard(
      "Tests",
      "",
      `SELECT test, COUNT(*) AS jobs, COUNT(DISTINCT run_id) AS runs, MIN(day) AS first_seen, MAX(day) AS last_seen
       FROM v_failures ${where} GROUP BY test ORDER BY jobs DESC`,
      p,
      [COL.test, COL.jobs, COL.runs, COL.first, COL.last],
    ),
    tableCard(
      "Signatures",
      "distinct error fingerprints under this cause",
      `SELECT f.signature_id, COUNT(*) AS jobs, MIN(f.day) AS first_seen, MAX(f.day) AS last_seen, hl.headline
       FROM v_failures f LEFT JOIN signature_headlines hl USING (signature_id)
       ${where.replace("rule_id", "f.rule_id")} GROUP BY f.signature_id ORDER BY jobs DESC`,
      p,
      [COL.signature, COL.jobs, COL.first, COL.last, COL.headline],
    ),
    recentJobs(where, p, { showCause: false }),
  );
}

function recentJobs(where, params, { showCause = true, showTest = true } = {}) {
  return tableCard(
    "Latest failed jobs",
    "newest first",
    `SELECT day, test, rule_id, failure_class, substrate || ' · ' || COALESCE(ubuntu, '?') || ' · ' || arch || ' · ' || channel AS config,
            failed_step_name, html_url
     FROM v_failures ${where} ORDER BY completed_at DESC, job_id DESC LIMIT 100`,
    params,
    [COL.day, showTest && COL.test, showCause && COL.cause, showCause && COL.kind, COL.config, { label: "Failed step", key: "failed_step_name" }, COL.job].filter(Boolean),
  );
}

function signature(id) {
  const p = { $sig: id };
  const where = "WHERE signature_id = $sig";
  const sig = one(
    `SELECT s.*, hl.headline FROM signatures s LEFT JOIN signature_headlines hl USING (signature_id)
     WHERE s.signature_id = $sig`,
    p,
  );
  if (!sig.signature_id) {
    app.append(h("h1", {}, "Unknown signature"), h("p", {}, "It may have been re-fingerprinted by a newer extractor."));
    return;
  }
  const k = one(
    `SELECT COUNT(*) AS jobs, COUNT(DISTINCT run_id) AS runs, COUNT(DISTINCT test) AS tests,
            MIN(day) AS first_seen, MAX(day) AS last_seen, MIN(rule_id) AS rule_id, MIN(failure_class) AS failure_class
     FROM v_failures ${where}`,
    p,
  );
  const issues = q("SELECT issue_number, issue_state FROM v_issues WHERE signature_id = $sig", p);
  app.append(
    h("h1", {}, "Signature ", h("code", {}, id), " ", kindBadge(k.failure_class)),
    h("p", { class: "lede" }, sig.headline || "", h("br"), "Cause: ", causeLink(k.rule_id)),
    kpis([
      ["failed jobs", fmt(k.jobs)],
      ["runs", fmt(k.runs)],
      ["tests", fmt(k.tests)],
      ["first seen", day(k.first_seen)],
      ["last seen", day(k.last_seen)],
      ["issues", issues.length ? issues.flatMap((i, n) => (n ? [", ", issueLink(i.issue_number, i.issue_state)] : [issueLink(i.issue_number, i.issue_state)])) : "none"],
    ]),
    h(
      "div",
      { class: "grid" },
      perDayByFieldChart("ubuntu", "Failed jobs per day, by Ubuntu release", where, p, ""),
      card(
        "Example error",
        `extractor v${sig.extractor_version}, normaliser v${sig.normaliser_version}`,
        h("pre", {}, sig.exemplar_excerpt || ""),
        h("details", {}, h("summary", {}, "Normalised pattern (what is hashed)"), h("pre", {}, sig.normalised_pattern || "")),
      ),
    ),
    tableCard(
      "Tests",
      "",
      `SELECT test, COUNT(*) AS jobs, MIN(day) AS first_seen, MAX(day) AS last_seen
       FROM v_failures ${where} GROUP BY test ORDER BY jobs DESC`,
      p,
      [COL.test, COL.jobs, COL.first, COL.last],
    ),
    ...whereItFails("signature_id = $sig", p),
    recentJobs(where, p),
  );
}

function tests() {
  const sql = `
SELECT f.test, COUNT(*) AS jobs, COUNT(DISTINCT f.run_id) AS runs,
       COUNT(DISTINCT COALESCE(f.rule_id, '')) AS causes,
       (SELECT g.rule_id FROM v_failures g WHERE g.test = f.test
        GROUP BY g.rule_id ORDER BY COUNT(*) DESC LIMIT 1) AS rule_id,
       MIN(f.day) AS first_seen, MAX(f.day) AS last_seen
FROM v_failures f
WHERE f.test IS NOT NULL
GROUP BY f.test
ORDER BY jobs DESC`;
  const rows = q(sql);
  const body = h("div");
  const draw = (needle) =>
    body.replaceChildren(
      table(
        [COL.test, COL.jobs, COL.runs, { label: "Causes", key: "causes", num: true }, { label: "Main cause", key: "rule_id", render: (r) => causeLink(r.rule_id) }, COL.first, COL.last],
        rows.filter((r) => !needle || r.test.toLowerCase().includes(needle)),
        { limit: 500 },
      ),
    );
  draw("");
  app.append(
    h("h1", {}, "Tests"),
    h("p", { class: "lede" }, "Every test that has failed at least once. Only failed jobs are stored, so this shows how often a test failed, not its pass rate."),
    h("div", { class: "toolbar" }, filterBox("Filter tests…", draw)),
    card("Tests with failures", [sqlLink(sql)], body),
  );
}

function test(nodeid) {
  const p = { $test: nodeid };
  const where = "WHERE test = $test";
  const k = one(
    `SELECT COUNT(*) AS jobs, COUNT(DISTINCT run_id) AS runs, COUNT(DISTINCT COALESCE(rule_id, '')) AS causes,
            MIN(day) AS first_seen, MAX(day) AS last_seen FROM v_failures ${where}`,
    p,
  );
  app.append(
    h("h1", {}, shortTest(nodeid)),
    h("p", { class: "lede" }, h("code", {}, nodeid)),
    kpis([
      ["failed jobs", fmt(k.jobs)],
      ["runs", fmt(k.runs)],
      ["causes", fmt(k.causes)],
      ["first failure", day(k.first_seen)],
      ["last failure", day(k.last_seen)],
    ]),
    h(
      "div",
      { class: "grid" },
      chartCard(
        "Failures per day, by cause",
        "click a bar to open the cause",
        `SELECT day, COALESCE(rule_id, '${NO_RULE}') AS rule_id, COUNT(*) AS jobs
         FROM v_failures ${where} GROUP BY day, rule_id ORDER BY day`,
        p,
        {
          mark: { type: "bar", tooltip: true },
          encoding: {
            x: { field: "day", type: "temporal", title: null },
            y: { field: "jobs", type: "quantitative", aggregate: "sum", title: "failed jobs" },
            color: { field: "cause", type: "nominal", title: "Cause" },
          },
        },
        {
          map: (r) => ({ ...r, cause: causeName(r.rule_id === NO_RULE ? null : r.rule_id) }),
          onClick: (d) => (location.hash = `#/cause/${encodeURIComponent(d.rule_id)}`),
        },
      ),
      tableCard(
        "Causes",
        "",
        `SELECT rule_id, MIN(failure_class) AS failure_class, COUNT(*) AS jobs, MAX(day) AS last_seen
         FROM v_failures ${where} GROUP BY rule_id ORDER BY jobs DESC`,
        p,
        [COL.cause, COL.kind, COL.jobs, COL.last],
      ),
    ),
    ...whereItFails("test = $test", p),
    recentJobs(where, p, { showTest: false }),
  );
}

function heatmap(params) {
  const days = Number(params.get("days") || 90);
  const sql = `
WITH w AS (
  SELECT * FROM v_failures
  WHERE test IS NOT NULL AND ($days = 0 OR day > date($t, '-' || $days || ' days'))
),
top AS (SELECT test FROM w GROUP BY test ORDER BY COUNT(*) DESC LIMIT 40)
SELECT w.day, w.test, COUNT(*) AS jobs,
       group_concat(DISTINCT COALESCE(w.rule_id, 'no rule')) AS causes
FROM w JOIN top USING (test)
GROUP BY w.day, w.test`;
  const p = { ...T(), $days: days };
  app.append(
    h("h1", {}, "Heatmap"),
    h(
      "p",
      { class: "lede" },
      "The 40 tests that failed most, per day. A full column is an outage (many tests failing together, usually " +
        "infrastructure); a full row is one test that keeps breaking. Click a cell to open the test.",
    ),
    h(
      "div",
      { class: "toolbar" },
      [
        ["30", "last 30 days"],
        ["90", "last 90 days"],
        ["0", "all time"],
      ].map(([d, label]) => h("a", { href: `#/heatmap?days=${d}` }, label)),
    ),
    chartCard(
      "Failures per test and day",
      days ? `last ${days} days` : "all time",
      sql,
      p,
      {
        mark: { type: "rect", tooltip: true },
        encoding: {
          x: { field: "day", type: "ordinal", timeUnit: "yearmonthdate", title: null, axis: { format: "%m-%d", labelAngle: -45 } },
          y: { field: "label", type: "nominal", title: null, sort: { op: "sum", field: "jobs", order: "descending" }, axis: { labelLimit: 320 } },
          color: { field: "jobs", type: "quantitative", title: "failed jobs", scale: { scheme: "orangered" } },
          tooltip: [{ field: "test" }, { field: "day", type: "temporal" }, { field: "jobs" }, { field: "causes" }],
        },
      },
      {
        height: 720,
        transform: (rows) => {
          // Name only, unless two of the tests shown share a name.
          const files = {};
          for (const r of rows) (files[r.test.split("::").pop()] ||= new Set()).add(r.test);
          return rows.map((r) => {
            const name = r.test.split("::").pop();
            return { ...r, label: files[name].size > 1 ? shortTest(r.test) : name };
          });
        },
        onClick: (d) => (location.hash = `#/test/${encodeURIComponent(d.test)}`),
      },
    ),
    tableCard(
      "Outage days",
      "days on which 10 or more different tests failed",
      `
SELECT f.day, COUNT(*) AS jobs, COUNT(DISTINCT f.test) AS tests,
       (SELECT g.rule_id FROM v_failures g WHERE g.day = f.day
        GROUP BY g.rule_id ORDER BY COUNT(*) DESC LIMIT 1) AS rule_id
FROM v_failures f
GROUP BY f.day
HAVING COUNT(DISTINCT f.test) >= 10
ORDER BY f.day DESC`,
      {},
      [COL.day, COL.jobs, COL.tests, { label: "Main cause", key: "rule_id", render: (r) => causeLink(r.rule_id) }],
      { empty: "No outage days." },
    ),
  );
}

function classifier() {
  const k = one(`
SELECT (SELECT COUNT(*) FROM rules) AS rules,
       (SELECT COUNT(DISTINCT rule_id) FROM v_failures
        WHERE rule_id IN (SELECT rule_id FROM rules)) AS matching,
       (SELECT ROUND(100.0 * SUM(failure_class <> 'unknown') / COUNT(*), 1) FROM v_failures) AS classified,
       (SELECT COUNT(DISTINCT signature_id) FROM v_failures WHERE failure_class = 'unknown') AS unknown_sigs`);
  app.append(
    h("h1", {}, "Classifier"),
    h(
      "p",
      { class: "lede" },
      "Failures are classified in two stages: a router that recognises infrastructure steps by name, then an " +
        "ordered rule pack that matches the error text. Every week an AI model drafts rules for the biggest " +
        "unclassified failures; only drafts that pass deterministic checks reach a pull request, and a human reviews it.",
    ),
    kpis([
      ["rule pack version", `v${S.meta.rule_pack_version}`],
      ["rules", fmt(k.rules)],
      ["rules matching current failures", fmt(k.matching)],
      ["of all failed jobs classified", `${k.classified}%`],
      ["unclassified signatures", fmt(k.unknown_sigs)],
    ]),
    h(
      "div",
      { class: "grid" },
      chartCard(
        "Signatures classified by each rule pack version",
        "when that version first ran",
        `
SELECT ruleset_version, COUNT(*) AS signatures, MIN(substr(classified_at, 1, 10)) AS first_run
FROM signature_classifications
WHERE classified_by = 'rules' AND failure_class <> 'unknown'
GROUP BY ruleset_version
ORDER BY ruleset_version`,
        {},
        {
          mark: { type: "bar", tooltip: true },
          encoding: {
            x: { field: "version", type: "ordinal", title: null, sort: null, axis: { labelAngle: 0 } },
            y: { field: "signatures", type: "quantitative", title: "signatures classified" },
            tooltip: [{ field: "version" }, { field: "first_run", title: "first ran" }, { field: "signatures" }],
          },
        },
        { map: (r) => ({ ...r, version: `v${r.ruleset_version} · ${r.first_run}` }) },
      ),
      classifiedShareChart(),
    ),
    tableCard(
      "Rule pack",
      "in match order; the first rule that matches wins",
      `
SELECT r.position, r.rule_id, r.failure_class, r.confidence,
       (SELECT COUNT(*) FROM v_failures f WHERE f.rule_id = r.rule_id) AS jobs,
       (SELECT COUNT(DISTINCT f.signature_id) FROM v_failures f WHERE f.rule_id = r.rule_id) AS signatures,
       (SELECT MAX(f.day) FROM v_failures f WHERE f.rule_id = r.rule_id) AS last_seen,
       r.notes
FROM rules r
ORDER BY r.position`,
      {},
      [
        { label: "#", key: "position", num: true },
        { label: "Rule", key: "rule_id", render: (r) => h("a", { href: `#/cause/${encodeURIComponent(r.rule_id)}` }, h("code", {}, r.rule_id)) },
        COL.kind,
        { label: "Confidence", key: "confidence", num: true },
        COL.jobs,
        { label: "Signatures", key: "signatures", num: true },
        { label: "Last matched", key: "last_seen", render: (r) => day(r.last_seen) },
        { label: "Why", key: "notes", wrap: true, render: (r) => (r.notes.length > 140 ? r.notes.slice(0, 139) + "…" : r.notes), title: (r) => r.notes },
      ],
      { limit: 100 },
    ),
    h(
      "div",
      { class: "grid" },
      tableCard(
        "Biggest unclassified failures",
        "what the AI rule proposer looks at next",
        `
SELECT f.signature_id, COUNT(*) AS jobs, COUNT(DISTINCT f.run_id) AS runs, MAX(f.day) AS last_seen, hl.headline
FROM v_failures f
LEFT JOIN signature_headlines hl USING (signature_id)
WHERE f.failure_class = 'unknown' AND f.signature_id IS NOT NULL
GROUP BY f.signature_id
ORDER BY jobs DESC
LIMIT 25`,
        {},
        [COL.signature, COL.jobs, COL.runs, COL.last, COL.headline],
      ),
      tableCard(
        "Step-name router",
        "stage A: failures in known infrastructure steps",
        `
SELECT rr.router_rule_id AS rule_id, rr.failure_class, COUNT(f.job_id) AS jobs
FROM router_rules rr
LEFT JOIN v_failures f ON f.rule_id = rr.router_rule_id
GROUP BY rr.router_rule_id, rr.failure_class
ORDER BY jobs DESC`,
        {},
        [{ label: "Router rule", key: "rule_id", render: (r) => h("a", { href: `#/cause/${encodeURIComponent(r.rule_id)}` }, h("code", {}, r.rule_id)) }, COL.kind, COL.jobs],
      ),
    ),
  );
}

// One issue the pipeline filed: is it still failing since it was filed?
function issue(number) {
  const p = { $n: Number(number) };
  const i = one(
    `SELECT i.*, hl.headline, s.exemplar_excerpt
     FROM v_issues i
     LEFT JOIN signatures s USING (signature_id)
     LEFT JOIN signature_headlines hl USING (signature_id)
     WHERE i.issue_number = $n`,
    p,
  );
  if (!i.issue_number) {
    app.append(h("h1", {}, `#${Number(number)}`), h("p", {}, "This issue was not filed by the CI metrics pipeline. ", githubIssue(number, "Open it on GitHub")));
    return;
  }
  // An issue tracks one signature, on one substrate unless filed for all ('*').
  const params = { $sig: i.signature_id, $sub: i.substrate, $opened: i.opened_at, $closed: i.closed_at };
  const cond = "signature_id = $sig AND ($sub = '*' OR substrate = $sub)";
  const where = `WHERE ${cond}`;
  const k = one(
    `SELECT
       (SELECT COUNT(*) FROM v_failures ${where} AND completed_at <= $opened) AS before,
       (SELECT COUNT(*) FROM v_failures ${where} AND completed_at > $opened) AS since,
       (SELECT COUNT(DISTINCT run_id) FROM v_failures ${where} AND completed_at > $opened) AS runs_failed_since,
       (SELECT COUNT(DISTINCT run_id) FROM v_runs WHERE completed_at > $opened) AS runs_since,
       (SELECT MAX(day) FROM v_failures ${where}) AS last_seen,
       (SELECT MIN(day) FROM v_failures ${where}) AS first_seen,
       (SELECT COUNT(*) FROM v_failures ${where} AND $closed IS NOT NULL AND completed_at > $closed) AS after_close,
       CAST(julianday($opened) - julianday((SELECT MAX(completed_at) FROM v_failures ${where})) AS INTEGER) AS quiet_before,
       CAST(julianday(COALESCE($closed, 'now')) - julianday($opened) AS INTEGER) AS days_open`,
    params,
  );
  const verdict =
    k.since > 0
      ? h("p", { class: "verdict up" }, `Still failing: ${fmt(k.since)} failed jobs in ${k.runs_failed_since} of the ${k.runs_since} runs since it was filed, most recently on ${day(k.last_seen)}.`)
      : k.runs_since >= 3
        ? h("p", { class: "verdict down" }, `Not seen since it was filed, across ${k.runs_since} runs.`)
        : h("p", { class: "verdict muted" }, `Not seen since it was filed, but only ${k.runs_since} run${k.runs_since === 1 ? " has" : "s have"} finished since, so it is too early to tell.`);
  const marks = [{ day: day(i.opened_at), label: "filed" }];
  if (i.closed_at) marks.push({ day: day(i.closed_at), label: `closed (${i.closed_reason || "?"})` });
  app.append(
    h("h1", {}, `#${i.issue_number} `, causeName(i.rule_id), " ", kindBadge(i.failure_class)),
    h(
      "p",
      { class: "lede" },
      i.headline || "",
      h("br"),
      githubIssue(i.issue_number, "Open on GitHub"),
      " · cause ",
      causeLink(i.rule_id),
      " · signature ",
      sigLink(i.signature_id),
      i.substrate !== "*" ? ` · on ${i.substrate} only` : "",
    ),
    verdict,
    k.after_close > 0 ? h("p", { class: "verdict up" }, `It came back after it was closed: ${fmt(k.after_close)} failed jobs since ${day(i.closed_at)}.`) : "",
    // A backfill can file an issue for a failure that had already stopped.
    k.since === 0 && k.quiet_before >= 14
      ? h("p", { class: "verdict muted" }, `Its last failure was ${k.quiet_before} days before it was filed, so it may have been fixed already.`)
      : "",
    kpis([
      ["state", i.issue_state + (i.closed_reason ? ` (${i.closed_reason})` : "")],
      ["filed", day(i.opened_at)],
      [i.closed_at ? "days it was open" : "days open", fmt(k.days_open)],
      ["failures before it was filed", fmt(k.before)],
      ["failures since it was filed", fmt(k.since)],
      ["last failure", day(k.last_seen)],
      ["times reopened", fmt(i.reopened_count)],
    ]),
    chartCard(
      "Failed jobs per day",
      "the dashed lines mark when the issue was filed and closed",
      `SELECT day, COALESCE(arch, '(none)') AS arch, COUNT(*) AS jobs
       FROM v_failures ${where} GROUP BY day, arch ORDER BY day`,
      params,
      {
        layer: [
          {
            mark: { type: "bar", tooltip: true },
            encoding: {
              x: { field: "day", type: "temporal", title: null },
              y: { field: "jobs", type: "quantitative", aggregate: "sum", title: "failed jobs" },
              color: { field: "arch", type: "nominal", title: "Architecture" },
            },
          },
          {
            data: { values: marks },
            mark: { type: "rule", strokeDash: [4, 3], color: "#8b949e", strokeWidth: 1.5 },
            encoding: { x: { field: "day", type: "temporal" } },
          },
          {
            data: { values: marks },
            mark: { type: "text", align: "left", baseline: "top", dx: 4, color: "#8b949e" },
            encoding: { x: { field: "day", type: "temporal" }, y: { value: 2 }, text: { field: "label" } },
          },
        ],
      },
    ),
    card("The error", `first seen ${day(k.first_seen)}`, h("pre", {}, i.exemplar_excerpt || "")),
    ...whereItFails(cond, params),
    tableCard(
      "Tests",
      "",
      `SELECT test, COUNT(*) AS jobs, MIN(day) AS first_seen, MAX(day) AS last_seen
       FROM v_failures ${where} GROUP BY test ORDER BY jobs DESC`,
      params,
      [COL.test, COL.jobs, COL.first, COL.last],
    ),
    recentJobs(where, params, { showCause: false }),
  );
}

function issues() {
  const rows = q(`
SELECT i.issue_number, i.issue_state, i.rule_id, i.failure_class, i.signature_id, i.substrate,
       i.opened_at, i.closed_at, i.closed_reason, i.reopened_count,
       CAST(julianday(COALESCE(i.closed_at, 'now')) - julianday(i.opened_at) AS INTEGER) AS days_open,
       (SELECT COUNT(*) FROM v_failures f
        WHERE f.signature_id = i.signature_id AND (i.substrate = '*' OR f.substrate = i.substrate)) AS jobs,
       (SELECT COUNT(*) FROM v_failures f
        WHERE f.signature_id = i.signature_id AND (i.substrate = '*' OR f.substrate = i.substrate)
          AND f.completed_at > i.opened_at) AS since_filed,
       (SELECT MAX(f.day) FROM v_failures f
        WHERE f.signature_id = i.signature_id AND (i.substrate = '*' OR f.substrate = i.substrate)) AS last_seen
FROM v_issues i
ORDER BY i.issue_number DESC`);
  const open = rows.filter((r) => r.issue_state === "open");
  const ages = open.map((r) => r.days_open).sort((a, b) => a - b);
  app.append(
    h("h1", {}, "Issues"),
    h(
      "p",
      { class: "lede" },
      "The pipeline files one issue per recurring product or test bug, comments when it keeps failing, closes it " +
        "when it has been quiet for two weeks, and reopens it if it comes back. Open an issue to see whether it " +
        "is still failing since it was filed.",
    ),
    kpis([
      ["open", fmt(open.length)],
      ["closed", fmt(rows.length - open.length)],
      ["median days open", ages.length ? fmt(ages[Math.floor(ages.length / 2)]) : "–"],
      ["reopened", fmt(rows.reduce((n, r) => n + (r.reopened_count || 0), 0))],
    ]),
    chartCard(
      "Open CI issues over time",
      "",
      `
WITH RECURSIVE d(day) AS (
  SELECT date(MIN(opened_at)) FROM v_issues
  UNION ALL
  SELECT date(day, '+1 day') FROM d WHERE day < date('now')
)
SELECT day,
       (SELECT COUNT(*) FROM v_issues i
        WHERE date(i.opened_at) <= d.day
          AND (i.closed_at IS NULL OR date(i.closed_at) > d.day)) AS open
FROM d
WHERE day IS NOT NULL`,
      {},
      {
        mark: { type: "area", line: true, opacity: 0.4 },
        encoding: {
          x: { field: "day", type: "temporal", title: null },
          y: { field: "open", type: "quantitative", title: "open issues" },
          tooltip: [{ field: "day", type: "temporal" }, { field: "open" }],
        },
      },
      { height: 180 },
    ),
    card(
      "All CI issues",
      [`${fmt(rows.length)} rows`],
      rows.length
        ? table(
            [
              { label: "Issue", key: "issue_number", num: true, render: (r) => issueLink(r.issue_number) },
              { label: "State", key: "issue_state" },
              COL.cause,
              COL.kind,
              COL.signature,
              { label: "Substrate", key: "substrate" },
              COL.jobs,
              { label: "Since filed", key: "since_filed", num: true, render: (r) => h("span", { class: r.since_filed ? "up" : "down" }, fmt(r.since_filed)) },
              COL.last,
              { label: "Opened", key: "opened_at", render: (r) => day(r.opened_at) },
              { label: "Closed", key: "closed_at", render: (r) => (r.closed_at ? `${day(r.closed_at)} (${r.closed_reason || "?"})` : "–") },
              { label: "Days open", key: "days_open", num: true },
            ],
            rows,
            { limit: 50 },
          )
        : h("p", { class: "muted" }, "No issues filed yet."),
    ),
  );
}

const EXAMPLES = {
  "Failed jobs per cause, last 30 days": `SELECT rule_id, failure_class, COUNT(*) AS jobs, COUNT(DISTINCT test) AS tests
FROM v_failures
WHERE day > date((SELECT MAX(completed_at) FROM runs), '-30 days')
GROUP BY rule_id, failure_class
ORDER BY jobs DESC;`,
  "One test's history": `SELECT day, rule_id, failure_class, arch, substrate, html_url
FROM v_failures
WHERE test LIKE '%test_version_upgrades%'
ORDER BY completed_at DESC;`,
  "Unclassified signatures": `SELECT s.signature_id, COUNT(*) AS jobs, hl.headline
FROM v_failures f
JOIN signatures s USING (signature_id)
JOIN signature_headlines hl USING (signature_id)
WHERE f.failure_class = 'unknown'
GROUP BY s.signature_id
ORDER BY jobs DESC;`,
  "amd64 vs arm64 per cause": `SELECT rule_id,
       SUM(arch = 'amd64') AS amd64,
       SUM(arch = 'arm64') AS arm64
FROM v_failures
GROUP BY rule_id
ORDER BY amd64 + arm64 DESC;`,
  "Failure rate per run": `SELECT completed_at, workflow, jobs_failure, jobs_total, failure_rate
FROM v_runs
ORDER BY completed_at DESC;`,
};

function sqlPage(params) {
  const editor = h("textarea", { spellcheck: "false" });
  editor.value = params.get("q") || EXAMPLES["Failed jobs per cause, last 30 days"];
  const out = h("div");
  const run = () => {
    const sql = editor.value;
    history.replaceState(null, "", "#/sql?q=" + encodeURIComponent(sql));
    const started = performance.now();
    try {
      const results = S.db.exec(sql);
      const ms = Math.round(performance.now() - started);
      const last = results[results.length - 1];
      if (!last) {
        out.replaceChildren(h("p", { class: "muted" }, `No rows (${ms} ms).`));
        return;
      }
      const rows = last.values.map((v) => Object.fromEntries(last.columns.map((c, i) => [c, v[i]])));
      const columns = last.columns.map((c) => ({
        label: c,
        key: c,
        num: rows.length > 0 && typeof rows[0][c] === "number",
        render: c === "html_url" ? (r) => ext(r[c], r[c]) : undefined,
      }));
      out.replaceChildren(
        h("p", { class: "muted" }, `${fmt(rows.length)} rows in ${ms} ms · `, h("a", { href: csvHref(last), download: "query.csv" }, "download CSV")),
        table(columns, rows, { limit: 2000 }),
      );
    } catch (error) {
      out.replaceChildren(h("p", { class: "error" }, String(error.message || error)));
    }
  };
  editor.addEventListener("keydown", (e) => {
    if (e.key === "Enter" && (e.metaKey || e.ctrlKey)) {
      e.preventDefault();
      run();
    }
  });
  const examples = h(
    "select",
    {
      onchange: (e) => {
        if (EXAMPLES[e.target.value]) {
          editor.value = EXAMPLES[e.target.value];
          run();
        }
      },
    },
    h("option", { value: "" }, "Examples…"),
    Object.keys(EXAMPLES).map((name) => h("option", { value: name }, name)),
  );
  const schema = q(`
SELECT m.name, m.type, group_concat(p.name, ', ') AS columns
FROM sqlite_master m, pragma_table_info(m.name) p
WHERE m.type IN ('table', 'view') AND m.name NOT LIKE 'sqlite_%'
GROUP BY m.name
ORDER BY m.type = 'table', m.name`);
  app.append(
    h("h1", {}, "SQL"),
    h(
      "p",
      { class: "lede" },
      "The whole store is loaded in your browser, so any SQLite query works and nothing leaves your machine. " +
        "Start from v_failures (one row per failed job, with its cause) and v_runs (one row per run). " +
        "Ctrl/⌘+Enter runs the query; the URL updates so you can share it.",
    ),
    h(
      "div",
      { class: "sql-layout" },
      h(
        "div",
        {},
        h("div", { class: "toolbar" }, h("button", { class: "primary", onclick: run }, "Run"), examples, h("a", { href: datasetteHref(), target: "_blank", rel: "noopener" }, "Open in Datasette Lite")),
        editor,
        out,
      ),
      card(
        "Schema",
        "",
        h(
          "div",
          { class: "schema" },
          schema.map((t) =>
            h("details", {}, h("summary", {}, h("code", {}, t.name), " ", h("span", { class: "muted" }, t.type)), h("p", { class: "muted" }, t.columns)),
          ),
        ),
      ),
    ),
  );
  run();
}

function csvHref(result) {
  const cell = (v) => (v === null ? "" : /[",\n]/.test(String(v)) ? `"${String(v).replace(/"/g, '""')}"` : String(v));
  const text = [result.columns, ...result.values].map((row) => row.map(cell).join(",")).join("\n");
  return URL.createObjectURL(new Blob([text], { type: "text/csv" }));
}

function datasetteHref() {
  return "https://lite.datasette.io/?url=" + encodeURIComponent(new URL("explore.db", location.href).href);
}

// ---------------------------------------------------------------- shell

const ROUTES = [
  [/^\/?$/, overview, "#/"],
  [/^\/causes$/, causes, "#/causes"],
  [/^\/cause\/(.+)$/, cause, "#/causes"],
  [/^\/signature\/([0-9a-f]+)$/, signature, "#/causes"],
  [/^\/tests$/, tests, "#/tests"],
  [/^\/test\/(.+)$/, test, "#/tests"],
  [/^\/heatmap$/, heatmap, "#/heatmap"],
  [/^\/classifier$/, classifier, "#/classifier"],
  [/^\/issues$/, issues, "#/issues"],
  [/^\/issue\/(\d+)$/, issue, "#/issues"],
  [/^\/sql$/, sqlPage, "#/sql"],
];

function route() {
  const raw = location.hash.replace(/^#/, "") || "/";
  const [path, query] = raw.split(/\?(.*)/s);
  const params = new URLSearchParams(query || "");
  app.replaceChildren();
  for (const [pattern, page, nav] of ROUTES) {
    const match = path.match(pattern);
    if (!match) continue;
    for (const link of document.querySelectorAll("#nav a")) {
      link.classList.toggle("active", link.getAttribute("href") === nav);
    }
    try {
      const args = match.slice(1).map(decodeURIComponent);
      page(...args, params);
    } catch (error) {
      app.append(h("p", { class: "error" }, `This page failed: ${error.message || error}`));
    }
    window.scrollTo(0, 0);
    return;
  }
  app.append(h("h1", {}, "Not found"), h("p", {}, h("a", { href: "#/" }, "Back to the overview")));
}

function header() {
  const k = one("SELECT (SELECT COUNT(*) FROM runs) AS runs, (SELECT COUNT(*) FROM jobs) AS jobs");
  document.getElementById("meta").replaceChildren(
    `Data through ${String(S.meta.data_through || "").replace("T", " ").slice(0, 16)} UTC · `,
    `${fmt(k.jobs)} failed jobs from ${fmt(k.runs)} runs · rule pack v${S.meta.rule_pack_version} · `,
    h("a", { href: "explore.db", download: "explore.db" }, "download explore.db"),
    " · ",
    h("a", { href: datasetteHref(), target: "_blank", rel: "noopener" }, "Datasette Lite"),
    " · ",
    ext(`https://github.com/${S.repo}/issues?q=label%3Aci-health`, "dashboard issue"),
  );
  document.getElementById("footer").replaceChildren(
    `Built ${String(S.meta.built_at || "").replace("T", " ").slice(0, 16)} UTC by the `,
    ext(`https://github.com/${S.repo}/actions/workflows/ci-metrics.yaml`, "CI metrics workflow"),
    " from the ",
    ext(`https://github.com/${S.repo}/tree/ci-metrics/ci/metrics-data`, "ci-metrics branch"),
    ". How it works: ",
    ext(`https://github.com/${S.repo}/blob/main/ci/metrics-data/README.md`, "README"),
    ". Rules: ",
    ext(`https://github.com/${S.repo}/blob/main/ci/failure_rules.yaml`, "failure_rules.yaml"),
    ". All queries run in your browser.",
  );
}

async function main() {
  try {
    const SQL = await initSqlJs({ locateFile: (file) => `vendor/${file}` });
    const response = await fetch("explore.db", { cache: "no-cache" });
    if (!response.ok) throw new Error(`explore.db: HTTP ${response.status}`);
    S.db = new SQL.Database(new Uint8Array(await response.arrayBuffer()));
    S.meta = Object.fromEntries(q("SELECT key, value FROM site_meta").map((r) => [r.key, r.value]));
    S.repo = /^[\w.-]+\/[\w.-]+$/.test(S.meta.repo || "") ? S.meta.repo : "canonical/k8s-snap";
    header();
    window.addEventListener("hashchange", route);
    route();
  } catch (error) {
    app.replaceChildren(h("h1", {}, "Could not load the data"), h("p", { class: "error" }, String(error.message || error)));
  }
}

main();
