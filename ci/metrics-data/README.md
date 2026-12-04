# CI metrics data

This directory is the canonical-facts half of the CI failure classification
pipeline described in
[`docs/proposals/003-ci-failure-classification-and-metrics.md`](https://github.com/canonical/k8s-snap/blob/main/docs/proposals/003-ci-failure-classification-and-metrics.md)
and
[`docs/dev/ci-failure-classification-delivery-plan.md`](https://github.com/canonical/k8s-snap/blob/main/docs/dev/ci-failure-classification-delivery-plan.md).
The pipeline itself lives under `ci/metrics/` and `ci/cmds/metrics.py`, reachable
via `python ci/k8s-ci.py metrics --help`.

## The `ci-metrics` branch

The committed state below is read from and written to a dedicated `ci-metrics`
branch, not `main`. `.github/workflows/ci-metrics.yaml` checks out `main` for
code, then layers this directory's state from `ci-metrics` on top before
running — so the pipeline's code changes with `main` (via normal PR review),
but its durable facts accumulate on `ci-metrics` independently of any single
code PR. The workflow pushes back to `ci-metrics` by compare-and-swap, never
`--force`; a rejected push means a concurrent run won and this run retries.

- **`metrics.sql`** — a deterministic `sqlite3 .dump` of the durable fact
  tables (runs, jobs, signatures, classifications, issue bridge state).
  `metrics.db` is rebuilt from this file at the start of every run
  (`metrics rebuild`) and is gitignored — the dump, not the binary database,
  is the thing under review and `git diff`/blame.
- **`reports/latest.md`** and **`signatures/catalogue.md`** — generated
  Markdown exports for humans, regenerated every run (`metrics report`) and
  force-added to the commit despite being gitignored on `main` (the ignore
  rule exists so local `tox -e metrics` runs don't dirty a `main` checkout;
  it does not apply to the facts this branch is meant to carry).
- **`reports/dashboard.md`** — the CI health dashboard (`metrics dashboard`):
  failed jobs per run, failures by kind and the top causes as Mermaid charts
  and tables, plus open and not-yet-filed issues. It is also the run summary
  of every workflow run, and the daily digest job mirrors it into a pinned
  issue labelled `ci-health` that the Mattermost digest links to. Set the
  `CI_METRICS_BOARD_URL` repository variable to link a GitHub Project board.
Nothing here is edited by hand. To inspect or rebuild locally:

```sh
git fetch origin ci-metrics
git show origin/ci-metrics:ci/metrics-data/metrics.sql > ci/metrics-data/metrics.sql
python ci/k8s-ci.py metrics rebuild
python ci/k8s-ci.py metrics rollup | less
```

## The CI failures website

`metrics site` builds a static website for people on the team: trends per
cause, test and signature, an outage heatmap, how the classifier is doing,
the CI issues, and a SQL page. There is no server. The page loads
`explore.db`, a copy of the store with flattening views (`v_failures`,
`v_runs`, `v_issues`, and `v_config`/`v_exposure` for the matrix), the rule pack (`rules`) and one-line summaries
(`signature_headlines`), into the browser with sql.js, and every chart is a
query whose SQL is one click away. The same file opens in Datasette Lite.

Every cause, signature and test page has a "Where it fails" section that
compares the failures with where the tests ran: per Ubuntu release,
Kubernetes track, channel risk, architecture and substrate, it shows the
share of runs that failed among the runs that tested that value since the
failure first appeared, and states findings such as "only 1.32–1.35" or
"only amd64, never on arm64 in 16 runs". Only failed jobs are stored, so the
denominator comes from the per-config test counts each run records.

The `site` job in the workflow publishes it to GitHub Pages daily, or on
dispatch with `publish_site`. It needs a one-time setup by a repository admin:

1. Settings > Pages > Build and deployment > Source: **GitHub Actions**.
2. Set the repository variable `CI_METRICS_SITE_URL` to the Pages URL
   (`https://<owner>.github.io/<repo>/`). Until it is set, the job is skipped
   and the dashboard does not link the site.

The site's JavaScript libraries (sql.js, Vega, Vega-Lite, vega-embed) are
downloaded at build time from pinned versions and checked against SHA-256
digests in `ci/metrics/website.py`, so the page loads no code from a CDN.
To preview locally:

```sh
python ci/k8s-ci.py metrics site --out /tmp/site
python -m http.server --directory /tmp/site 8000   # open http://localhost:8000
```

## What runs when

`.github/workflows/ci-metrics.yaml` has four triggers:

| Trigger | What it does |
|---|---|
| `workflow_run` completion of Nightly/Weekly/Lint and integration | Ingests just the run that completed, classifies, regenerates reports, dry-runs (or posts, if `post_issues` was set) the issue bridge. Lowest latency. |
| Hourly `schedule` | Re-ingests a short backfill window for the two scheduled workflows only, to self-heal any `workflow_run` delivery GitHub dropped. Ingest is an upsert keyed on `(run_id, attempt)`, so overlap with the per-run trigger is harmless. |
| Daily `schedule` | Everything the hourly run does, plus a Mattermost digest (`metrics digest`) leading with attribution and delta, per the delivery plan, and a refresh of the pinned dashboard issue the digest links to. |
| `workflow_dispatch` | Manual trigger. `post_issues: true` posts real issues instead of dry-running; an optional `backfill_since` input (e.g. `90d`) re-ingests a historical window, for the one-time Day-0 baseline the delivery plan describes. |

The issue bridge itself (`metrics open-issues`) stays `--dry-run` by default
on every trigger; only `workflow_dispatch` with `post_issues: true` can create
or update real GitHub issues, and even then it is gated on the recurrence
threshold and daily budget described in the delivery plan.

## Signatures, rules and issue lifecycle

- **Signature versions.** A signature is the hash of an excerpt taken from the
  *failed step* of a job log (post-failure steps such as artifact upload are
  ignored, and wrapper verdicts like `Failed after 5 attempts` give way to the
  tool's own error line). Bumping `EXTRACTOR_VERSION` or `NORMALISER_VERSION` in
  `ci/metrics/signature.py` changes signature IDs; the workflow's
  `fetch-logs --reextract` re-fingerprints stored jobs while GitHub still
  retains their logs, and a job whose log has expired keeps its old signature.
  Issues are not migrated: an issue filed against a pre-bump signature stays
  as it is (quiet close skips it, since its signature no longer has jobs), and
  the successor signature is a new candidate. Avoid bumping while bridge
  issues are open, or retire them by hand.
- **Rule pack.** `ci/failure_rules.yaml` is ordered (first match wins) and
  grouped by tier so an environment cause beats the product command it
  broke. Rules match excerpt text and job metadata, never signature IDs, and
  every rule carries real `examples` that loading verifies are classified by
  that rule. Each `classify` run recomputes the current ruleset from scratch
  and records its `version` in `schema_meta`; rows from earlier versions stay
  as history but no longer count, so narrowing or deleting a rule
  un-classifies what it matched. `.agents/skills/ci-failure-rules/` is the
  authoring guide.
- **Failed commands.** A `subprocess.CalledProcessError` excerpt ends with a
  `stderr: ...` line carrying the failed command's own error. It comes from
  the harness's `stderr=` record for the *last* command executed in the
  failing test phase (setup, call or teardown), never from an earlier retry
  that recovered. Commands run outside the retry wrapper log no such record;
  for those, the last line of pytest's captured stderr is used if it is
  error-shaped, which can misattribute when the failed command captured its
  own stderr and printed nothing. Without this line an unreachable Snap Store
  and a broken refresh hook produce the same excerpt. Generated pod names
  are normalised so a timed-out `kubectl wait` stays one signature.
- **Rule proposals.** Every Monday (or on dispatch with `propose_rules`), a
  model drafts rules for the biggest unclassified signatures with
  `metrics propose-rules`, and only drafts that pass deterministic checks are
  kept: real examples, no shadowing, they classify their target, they move
  nothing already classified, and they pass the precision check below. The
  model runs in an unprivileged job, through OpenRouter with the triage
  bot's key (`TRIAGE_OPENROUTER_API_KEY` in the `triage-bot` environment); a
  separate job re-validates the pack and opens a pull request with
  `BOT_TOKEN`. See `.agents/skills/ci-failure-rules/`.
- **Rule precision.** `metrics check-rules` reports, per rule in
  `ci/failure_rules.yaml`, how many signatures and jobs it classifies and how
  often its `excerpt_pattern` also hits the error lines of *successful* jobs
  that ran the same tests. Following OpenStack elastic-recheck, more than 10%
  green hits marks a rule `imprecise`: it is matching a symptom (typically
  retry noise), not a root cause. Run it on any new rule before merging
  (`--fail-on-imprecise` makes it a gate); the daily digest job also appends
  the report to its run summary.
- **Quiet close.** An open bridge issue whose signature has not recurred for
  14 days (`--quiet-close-days`, `0` disables) is closed with a comment, but
  only if at least 3 stored runs (`--quiet-close-min-runs`) of the same
  workflows collected tests in the same matrix configs during that window, so
  a disabled workflow or an ingest outage is never mistaken for a fix. Only
  per-config test counts are stored, so a single skipped test is not detected. A recurrence reopens a quiet-closed issue
  directly; an issue a human closed still needs the provable-freshness check
  from the proposal, and a closed issue is only ever touched after a *new*
  occurrence.
