#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"

make user-plan-full
make trap-csr-stress SEED=41
make mem-error-stress SEED=42
make lsu-latency-stress SEED=43
make reset-recovery-stress SEED=44

scripts/user_plan/merge_user_plan_coverage.sh
scripts/user_plan/summarize_user_plan.sh > build/reports/user_plan/user_plan_run_summary.txt

echo "[INFO] Coverage-closure plus summary: build/reports/user_plan/user_plan_run_summary.txt"
echo "[INFO] Coverage summary: build/reports/user_plan/user_plan_coverage_summary.txt"
