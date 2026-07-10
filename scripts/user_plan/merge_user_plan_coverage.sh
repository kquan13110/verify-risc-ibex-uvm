#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"
mkdir -p build/coverage build/reports/user_plan

pass_ucdbs=()
skipped=()
while IFS= read -r log; do
  if grep -q "RISC-V DV program reported TEST_PASS" "$log" &&
     grep -q "UVM_ERROR :    0" "$log" &&
     grep -q "UVM_FATAL :    0" "$log" &&
     grep -Eq "Scoreboard checks=.*fail=0" "$log"; then
    base="$(basename "$log" .log)"
    ucdb="build/coverage/${base}.ucdb"
    if [[ -f "$ucdb" ]]; then
      pass_ucdbs+=("$ucdb")
    else
      skipped+=("$log -> missing ${ucdb}")
    fi
  else
    skipped+=("$log -> not PASS-clean")
  fi
done < <(find build/logs -maxdepth 1 -type f -name "*.log" ! -name "spike_*.log" | sort)

if [[ "${#pass_ucdbs[@]}" -eq 0 ]]; then
  echo "[ERROR] No PASS UCDBs found to merge under build/coverage" >&2
  exit 1
fi

printf "%s\n" "${pass_ucdbs[@]}" > build/reports/user_plan/user_plan_merged_ucdb_list.txt
cp build/reports/user_plan/user_plan_merged_ucdb_list.txt \
  build/reports/user_plan/user_plan_ucdb_list.txt
printf "%s\n" "${skipped[@]}" > build/reports/user_plan/user_plan_skipped_ucdb_list.txt
vcover merge -out build/coverage/user_plan_merged.ucdb "${pass_ucdbs[@]}"
vcover report -summary -codeAll -cvg -assert \
  -output build/reports/user_plan/user_plan_coverage_summary.txt \
  build/coverage/user_plan_merged.ucdb
vcover report -details -zeros -cvg \
  -output build/reports/user_plan/user_plan_coverage_detail.txt \
  build/coverage/user_plan_merged.ucdb

echo "[INFO] Merged ${#pass_ucdbs[@]} UCDBs"
echo "[INFO] Merged list: build/reports/user_plan/user_plan_merged_ucdb_list.txt"
echo "[INFO] Skipped list: build/reports/user_plan/user_plan_skipped_ucdb_list.txt"
echo "[INFO] Summary: build/reports/user_plan/user_plan_coverage_summary.txt"
echo "[INFO] Detail : build/reports/user_plan/user_plan_coverage_detail.txt"
