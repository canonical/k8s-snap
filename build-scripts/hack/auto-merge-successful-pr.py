#!/bin/env python3

import shlex
import subprocess
import json
import sys

LABEL = "automerge"
PASSING_CONCLUSIONS = {"success", "skipped", "neutral"}


def sh(cmd: str) -> str:
    """Run a shell command and return its output."""
    _pipe = subprocess.PIPE
    result = subprocess.run(shlex.split(cmd), stdout=_pipe, stderr=_pipe, text=True)
    if result.returncode != 0:
        raise Exception(f"Error running command: {cmd}\nError: {result.stderr}")
    return result.stdout.strip()


def get_pull_requests() -> list:
    """Fetch open pull requests matching some label."""
    prs_json = sh("gh pr list --state open --json number,labels,headRefOid")
    prs = json.loads(prs_json)
    return [pr for pr in prs if any(label["name"] == LABEL for label in pr["labels"])]


def head_runs_passed(head_sha: str) -> bool:
    """Check that PR workflows ran on the head commit and every latest run passed.

    Runs awaiting approval create no check runs, so `gh pr checks` alone
    cannot tell skipped CI apart from green CI.
    """
    runs = json.loads(sh(
        f"gh api --paginate --slurp "
        f"repos/{{owner}}/{{repo}}/actions/runs?head_sha={head_sha}&per_page=100"
    ))
    latest = {}
    for page in runs:
        for run in page["workflow_runs"]:
            key = (run["workflow_id"], run["event"])
            if key not in latest or run["created_at"] > latest[key]["created_at"]:
                latest[key] = run
    # Dynamic runs (CodeQL, Copilot) don't prove the repo's own CI was triggered.
    return any(run["event"] == "pull_request" for run in latest.values()) and all(
        run["status"] == "completed" and run["conclusion"] in PASSING_CONCLUSIONS
        for run in latest.values()
    )


def check_pr_passed(pr_number, head_sha) -> bool:
    """Check if all status checks passed for the given PR."""
    if not head_runs_passed(head_sha):
        return False

    # gh pr checks exits non-zero when checks are pending or failed, but still
    # emits valid JSON to stdout. Avoid raising so pending PRs are quietly
    # skipped rather than counted as processing errors.
    _pipe = subprocess.PIPE
    result = subprocess.run(
        shlex.split(f"gh pr checks {pr_number} --json bucket"),
        stdout=_pipe, stderr=_pipe, text=True
    )
    if not result.stdout.strip():
        return False
    checks = json.loads(result.stdout.strip())
    return all(check["bucket"] in ["pass", "skipping"] for check in checks)


def merge_pr(pr_number, head_sha) -> None:
    """Merge the PR using admin bypass, no review step required."""
    print(f"All status checks passed for PR #{pr_number}. Proceeding with merge...")
    # Refuse the merge if the head moved after the checks were evaluated.
    sh(f"gh pr merge {pr_number} --admin --squash --match-head-commit {head_sha}")


def process_pull_requests():
    """Process the PRs and merge if checks have passed."""
    prs = get_pull_requests()
    failed = []

    for pr in prs:
        pr_number: int = pr["number"]
        try:
            if check_pr_passed(pr_number, pr["headRefOid"]):
                merge_pr(pr_number, pr["headRefOid"])
            else:
                print(f"Status checks have not passed for PR #{pr_number}. Skipping merge.")
        except Exception as e:
            print(f"Failed to merge PR #{pr_number}: {e}")
            failed.append(pr_number)

    if failed:
        print(f"The following PRs failed to merge: {failed}")
        sys.exit(1)


if __name__ == "__main__":
    process_pull_requests()
