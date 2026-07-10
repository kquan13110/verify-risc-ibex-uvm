#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"
mkdir -p build/reports/user_plan

ts="$(date +%Y%m%d_%H%M%S)"
make coverage-closure-smoke "$@" 2>&1 | tee "build/reports/user_plan/coverage_closure_smoke_${ts}.log"
scripts/user_plan/merge_user_plan_coverage.sh
scripts/user_plan/summarize_user_plan.sh | tee build/reports/user_plan/user_plan_run_summary.txt
