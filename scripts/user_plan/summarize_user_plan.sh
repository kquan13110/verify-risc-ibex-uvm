#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"

is_pass_log() {
  local log="$1"
  grep -q "RISC-V DV program reported TEST_PASS" "$log" &&
    grep -q "UVM_ERROR :    0" "$log" &&
    grep -q "UVM_FATAL :    0" "$log" &&
    grep -Eq "Scoreboard checks=.*fail=0" "$log"
}

print_log_status() {
  local label="$1"
  local log="$2"
  local base
  base="$(basename "$log" .log)"
  if is_pass_log "$log"; then
    printf "  %-45s PASS\n" "$label"
  else
    printf "  %-45s FAIL\n" "$label"
  fi
}

count_group() {
  local pattern="$1"
  local total=0
  local pass=0
  local log
  while IFS= read -r log; do
    [[ -n "$log" ]] || continue
    total=$((total + 1))
    if is_pass_log "$log"; then
      pass=$((pass + 1))
    fi
  done < <(find build/logs -maxdepth 1 -type f -name "$pattern" | sort)
  printf "%d %d" "$total" "$pass"
}

echo "== User plan regression summary =="
echo

echo "Directed regression:"
directed_total=0
directed_pass=0
for entry in \
  "single_instr:single_instr_*.log" \
  "exception_illegal:exception_illegal_*.log" \
  "lsu_corner:lsu_corner_*.log" \
  "branch_jump:branch_jump_*.log" \
  "csr_priv:csr_priv_*.log" \
  "interrupt_debug:interrupt_debug_*.log" \
  "pipeline_hazard:pipeline_hazard_*.log"; do
  name="${entry%%:*}"
  pattern="${entry#*:}"
  while IFS= read -r log; do
    [[ -n "$log" ]] || continue
    seed="${log##*_}"
    seed="${seed%.log}"
    directed_total=$((directed_total + 1))
    if is_pass_log "$log"; then directed_pass=$((directed_pass + 1)); fi
    print_log_status "${name} seed ${seed}" "$log"
  done < <(find build/logs -maxdepth 1 -type f -name "$pattern" | sort)
done
echo "Directed totals: ${directed_pass}/${directed_total} PASS"
echo

echo "Coverage-closure stress regression:"
stress_total=0
stress_pass=0
for entry in \
  "lsu_stress:lsu_stress_*.log" \
  "exception_stress:exception_stress_*.log" \
  "irq_wfi_stress:irq_wfi_stress_*.log" \
  "debug_stress:debug_stress_*.log" \
  "reset_active_stress:reset_active_stress_*.log"; do
  name="${entry%%:*}"
  pattern="${entry#*:}"
  while IFS= read -r log; do
    [[ -n "$log" ]] || continue
    seed="${log##*_}"
    seed="${seed%.log}"
    stress_total=$((stress_total + 1))
    if is_pass_log "$log"; then stress_pass=$((stress_pass + 1)); fi
    print_log_status "${name} seed ${seed}" "$log"
  done < <(find build/logs -maxdepth 1 -type f -name "$pattern" | sort)
done
echo "Coverage-closure stress totals: ${stress_pass}/${stress_total} PASS"
echo

echo "Coverage-closure pass2 regression:"
pass2_total=0
pass2_pass=0
for entry in \
  "trap_csr_stress:trap_csr_stress_*.log" \
  "mem_error_stress:mem_error_stress_*.log" \
  "lsu_latency_stress:lsu_latency_stress_*.log" \
  "reset_recovery_stress:reset_recovery_stress_*.log" \
  "debug_entry_stress:debug_entry_stress_*.log"; do
  name="${entry%%:*}"
  pattern="${entry#*:}"
  while IFS= read -r log; do
    [[ -n "$log" ]] || continue
    seed="${log##*_}"
    seed="${seed%.log}"
    pass2_total=$((pass2_total + 1))
    if is_pass_log "$log"; then pass2_pass=$((pass2_pass + 1)); fi
    print_log_status "${name} seed ${seed}" "$log"
  done < <(find build/logs -maxdepth 1 -type f -name "$pattern" | sort)
done
echo "Coverage-closure pass2 totals: ${pass2_pass}/${pass2_total} PASS"
echo

echo "Random RISC-V DV regression:"
random_total=0
random_pass=0
while IFS= read -r log; do
  [[ -n "$log" ]] || continue
  base="$(basename "$log" .log)"
  seed="${base##*_}"
  test_name="${base#random_}"
  test_name="${test_name%_${seed}}"
  random_total=$((random_total + 1))
  if is_pass_log "$log"; then random_pass=$((random_pass + 1)); fi
  print_log_status "${test_name} seed ${seed}" "$log"
done < <(find build/logs -maxdepth 1 -type f -name "random_riscv_*_*.log" | sort)
echo "Random totals: ${random_pass}/${random_total} PASS"
echo

echo "Overall totals: $((directed_pass + stress_pass + pass2_pass + random_pass))/$((directed_total + stress_total + pass2_total + random_total)) PASS"
echo

echo "== Coverage summary =="
if [[ -f build/reports/user_plan/user_plan_coverage_summary.txt ]]; then
  grep -E "Assertions|Covergroups|Covergroup Bins|Total coverage" \
    build/reports/user_plan/user_plan_coverage_summary.txt || true
else
  echo "Coverage summary not found. Run scripts/user_plan/merge_user_plan_coverage.sh first."
fi
echo

echo "== User covergroup summary =="
if [[ -f build/reports/user_plan/user_plan_coverage_detail.txt ]]; then
  awk '
    /TYPE \/ibex_uvm_pkg\/ibex_coverage_collector\/(vplan_cg|rvfi_cg|mem_cg|irq_cg|ctrl_cg|single_instr_cg|exception_illegal_cg|lsu_corner_cg|branch_jump_cg|csr_priv_cg|interrupt_debug_cg|pipeline_hazard_cg)/ {
      name = $0
      sub(/^.*collector\//, "", name)
      sub(/[[:space:]].*$/, "", name)
      if (!(name in seen)) {
        seen[name] = 1
        for (i = 1; i <= NF; i++) {
          if ($i ~ /%$/) {
            printf "  %-28s %s\n", name, $i
            next
          }
        }
        pending = name
      }
      next
    }
    pending && /%/ {
      printf "  %-28s %s\n", pending, $1
      pending = ""
    }
  ' build/reports/user_plan/user_plan_coverage_detail.txt
else
  echo "Coverage detail not found. Run scripts/user_plan/merge_user_plan_coverage.sh first."
fi
echo

echo "== First errors =="
grep -RE "UVM_ERROR[[:space:]]*:[[:space:]]*[1-9]|UVM_FATAL[[:space:]]*:[[:space:]]*[1-9]|\\*\\* Error|\\*\\* Fatal|Spike cosim mismatch|TEST_FAIL" \
  build/logs/*.log 2>/dev/null | head -100 || true
