#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"
mkdir -p build/reports/user_plan

failures=()
read -r -a arith_seeds <<< "${RVDV_RANDOM_SEEDS_ARITH:-100 101 102 103 104}"
read -r -a rand_seeds  <<< "${RVDV_RANDOM_SEEDS_RAND:-200 201 202 203 204}"
read -r -a jump_seeds  <<< "${RVDV_RANDOM_SEEDS_JUMP:-300 301 302 303 304}"
read -r -a loop_seeds  <<< "${RVDV_RANDOM_SEEDS_LOOP:-400 401 402 403 404}"

run_rvdv_group() {
  local test_name="$1"
  shift
  for seed in "$@"; do
    echo "[RVDV] Running ${test_name} seed ${seed}"
    if ! make random RVDV_TEST="${test_name}" SEED="${seed}" UVM_TEST=ibex_single_instr_test; then
      failures+=("${test_name}:${seed}")
      if [[ "${ALLOW_RANDOM_FAIL:-0}" != "1" ]]; then
        echo "[ERROR] Random RISC-V DV run failed: ${test_name} seed ${seed}" >&2
        exit 1
      fi
      echo "[WARN] Continuing after random failure because ALLOW_RANDOM_FAIL=1" >&2
    fi
  done
}

run_rvdv_group riscv_arithmetic_basic_test "${arith_seeds[@]}"
run_rvdv_group riscv_rand_instr_test       "${rand_seeds[@]}"
run_rvdv_group riscv_jump_stress_test      "${jump_seeds[@]}"
run_rvdv_group riscv_loop_test             "${loop_seeds[@]}"

if [[ "${#failures[@]}" -ne 0 ]]; then
  {
    echo "Random RISC-V DV failures:"
    printf "  %s\n" "${failures[@]}"
  } | tee build/reports/user_plan/random_regression_failures.txt
  exit 1
fi

echo "[INFO] Random RISC-V DV regression completed: 20/20 runs passed"
