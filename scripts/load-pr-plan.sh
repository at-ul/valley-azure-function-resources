#!/usr/bin/env bash
set -euo pipefail

PlanSummary="$(python3 "$(dirname "$BASH_SOURCE")/pr_plan_summary.py")"
export PlanSummary
printf '%s\n' "$PlanSummary"
