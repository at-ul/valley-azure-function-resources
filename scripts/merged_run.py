#!/usr/bin/env python3
"""Read and report the terminal result of the exact dev merge's VCS run."""
import os
import re
import sys
import time
from urllib.parse import urlencode

from pr_plan_summary import get_json, TFC, WORKSPACE, REPO

TERMINAL_FAILURE = {"errored", "canceled", "discarded", "force_canceled", "policy_soft_failed"}


def relationship(document, name):
    return (document.get("relationships", {}).get(name, {}).get("data") or {}).get("id")


def apply_summary(run, token):
    apply_id = relationship(run, "apply")
    if not apply_id or not re.fullmatch(r"apply-[A-Za-z0-9]+", apply_id):
        raise ValueError("Missing or invalid HCP apply ID")
    record = get_json(f"{TFC}/api/v2/applies/{apply_id}", token)["data"]
    attrs = record["attributes"]
    if record["id"] != apply_id or attrs["status"] != "finished":
        raise ValueError("Expected the completed apply for this run")
    counts = [attrs[key] for key in ("resource-additions", "resource-changes", "resource-destructions")]
    if any(type(n) is not int or n < 0 for n in counts):
        raise ValueError("Invalid HCP apply counts")
    added, changed, destroyed = counts
    return (f"Terraform apply summary ({apply_id}):\n"
            f"Added: {added} | Changed: {changed} | Destroyed: {destroyed}")


def main():
    try:
        commit = os.environ["MERGE_SHA"]
        token = os.environ["TFC_TOKEN"]
        if not re.fullmatch(r"[0-9a-f]{40}", commit):
            raise ValueError("Invalid merge commit")
        workspace = get_json(f"{TFC}/api/v2/workspaces/{WORKSPACE}", token)["data"]
        attrs = workspace["attributes"]
        vcs = attrs.get("vcs-repo") or {}
        if attrs.get("auto-apply") is not True or vcs.get("identifier", "").lower() != REPO.lower() or vcs.get("branch") != "dev":
            raise ValueError("Workspace must use auto-apply and the expected dev repository")
        deadline = time.monotonic() + 1800
        run_id = None
        while time.monotonic() < deadline:
            if run_id is None:
                query = urlencode({"search[commit]": commit, "filter[operation]": "plan_and_apply",
                                   "filter[source]": "tfe-configuration-version", "page[size]": 100})
                url = f"{TFC}/api/v2/workspaces/{WORKSPACE}/runs?{query}"
                matches = []
                while url:
                    page = get_json(url, token)
                    for candidate in page["data"]:
                        cv = relationship(candidate, "configuration-version")
                        if not cv or not re.fullmatch(r"cv-[A-Za-z0-9]+", cv):
                            continue
                        origin = get_json(f"{TFC}/api/v2/configuration-versions/{cv}/ingress-attributes", token)["data"]["attributes"]
                        if (origin.get("commit-sha"), origin.get("branch"), origin.get("identifier", "").lower(), origin.get("is-pull-request")) == (commit, "dev", REPO.lower(), False):
                            matches.append(candidate)
                    url = page.get("links", {}).get("next")
                    if url and not url.startswith(TFC + "/api/v2/"):
                        raise ValueError("Unexpected pagination host")
                if len(matches) > 1:
                    raise ValueError("Multiple VCS runs match the merge commit")
                if matches:
                    run_id = matches[0]["id"]
                    if not re.fullmatch(r"run-[A-Za-z0-9]+", run_id):
                        raise ValueError("Invalid run ID")
            if run_id:
                run = get_json(f"{TFC}/api/v2/runs/{run_id}", token)["data"]
                if relationship(run, "workspace") != WORKSPACE or run["attributes"].get("plan-only") is not False:
                    raise ValueError("Unexpected workspace or speculative run")
                status = run["attributes"]["status"]
                run_url = f"{TFC}/app/Ahead/workspaces/valley-functions-dev/runs/{run_id}"
                if status in TERMINAL_FAILURE:
                    raise ValueError(f"HCP Terraform run {status}: {run_url}")
                if status in {"applied", "planned_and_finished"}:
                    if status == "planned_and_finished" and run["attributes"].get("has-changes") is not False:
                        raise ValueError(f"Plan finished without an apply: {run_url}")
                    summary = (apply_summary(run, token) if status == "applied"
                               else "No changes. Terraform skipped apply.")
                    print(run_url, status, summary, sep="\n")
                    return 0
            time.sleep(10)
        raise TimeoutError(f"Timed out waiting for the HCP Terraform result for {run_id or commit}")
    except (KeyError, ValueError, OSError, TimeoutError) as exc:
        print(f"Cannot safely select the merge-triggered run: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
