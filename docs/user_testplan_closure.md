# User Testplan Closure

## 1. Mục tiêu chỉnh sửa

Mục tiêu là mở rộng UVM standalone `Verify_RISC_Ibex-main` từ smoke/random bring-up sang regression cơ bản theo 7 group testplan:

1. Single instruction - all supported ISA
2. Exception / Illegal
3. Memory / LSU corner
4. Branch / Jump corner
5. CSR / Privileged
6. Interrupt / Debug
7. Pipeline / Hazard

Các thay đổi giữ nguyên nền UVM hiện có: top, env, agent, scoreboard, Spike cosim, assertions, Makefile flow. Không tắt scoreboard hoặc assertion để làm test PASS.

## 2. Các file đã thêm

Directed firmware:

- `firmware/user_tests/single_instr_rv32i.S`
- `firmware/user_tests/exception_illegal.S`
- `firmware/user_tests/lsu_corner.S`
- `firmware/user_tests/branch_jump_corner.S`
- `firmware/user_tests/csr_privileged.S`
- `firmware/user_tests/interrupt_debug.S`
- `firmware/user_tests/pipeline_hazard.S`

UVM organization:

- `tb/env/ibex_env_cfg.sv`
- `tb/coverage/ibex_coverage_collector.sv`

Regression scripts:

- `scripts/user_plan/run_single_instr.sh`
- `scripts/user_plan/run_exception_illegal.sh`
- `scripts/user_plan/run_lsu_corner.sh`
- `scripts/user_plan/run_branch_jump.sh`
- `scripts/user_plan/run_csr_priv.sh`
- `scripts/user_plan/run_interrupt_debug.sh`
- `scripts/user_plan/run_pipeline_hazard.sh`
- `scripts/user_plan/run_user_plan_smoke.sh`
- `scripts/user_plan/run_user_plan_full.sh`
- `scripts/user_plan/merge_user_plan_coverage.sh`
- `scripts/user_plan/summarize_user_plan.sh`

Documentation:

- `docs/user_testplan_closure.md`
- `docs/functional_coverage_guide.md`

## 3. Các file đã sửa

- `Makefile`: thêm build rule cho firmware user, target 7 group, `user-plan-smoke`, `user-plan-full`, và `UVM_TEST` override cho random.
- `tb/tests/ibex_tests.sv`: thêm hook `configure_test`, thêm 7 UVM test class và direct IRQ sequence.
- `tb/env/ibex_env.sv`: giữ environment, scoreboard, instantiate/connect coverage collector.
- `tb/env/ibex_env_cfg.sv`: tách environment config để coverage collector compile trước env.
- `tb/coverage/ibex_coverage_collector.sv`: chứa covergroup theo 7 group và vplan/RVFI/memory/IRQ/control coverage.
- `filelists/tb.f`: thêm include path `tb/coverage`.
- `tb/pkg/ibex_uvm_pkg.sv`: include `ibex_env_cfg.sv` và `ibex_coverage_collector.sv` trước `ibex_env.sv`.
- `tb/assertions/ibex_protocol_sva.sv`: thêm checker byte-enable store cho dmem.
- `tb/pkg/ibex_uvm_pkg.sv`: đã có thêm `_cov_ctrl` từ bước coverage trước.
- `scripts/gen_riscv_dv.py`: cho phép override GCC opts qua `VERIFY_RISCV_DV_GCC_OPTS`.

## 4. Mapping 7 group testplan

| Group | Firmware | UVM test | Make target | Coverage |
|---|---|---|---|---|
| Single instruction | `single_instr_rv32i.S` | `ibex_single_instr_test` | `make single-instr` | `single_instr_cg` |
| Exception / Illegal | `exception_illegal.S` | `ibex_exception_illegal_test` | `make exception-illegal` | `exception_illegal_cg` |
| Memory / LSU | `lsu_corner.S` | `ibex_lsu_corner_test` | `make lsu-corner` | `lsu_corner_cg` |
| Branch / Jump | `branch_jump_corner.S` | `ibex_branch_jump_test` | `make branch-jump` | `branch_jump_cg` |
| CSR / Privileged | `csr_privileged.S` | `ibex_csr_priv_test` | `make csr-priv` | `csr_priv_cg` |
| Interrupt / Debug | `interrupt_debug.S` | `ibex_interrupt_debug_test` | `make interrupt-debug` | `interrupt_debug_cg` |
| Pipeline / Hazard | `pipeline_hazard.S` | `ibex_pipeline_hazard_test` | `make pipeline-hazard` | `pipeline_hazard_cg` |

## 5. Mapping 7 group sang F001-F015

| User group | Related vplan features |
|---|---|
| Single instruction | F004, F005, F006, F014, F015 |
| Exception / Illegal | F008, F010, F015 |
| Memory / LSU | F002, F003, F011, F015 |
| Branch / Jump | F006, F007, F015 |
| CSR / Privileged | F008, F010, F015 |
| Interrupt / Debug | F009, F013, F015 |
| Pipeline / Hazard | F007, F011, F014, F015 |

## 6. Functional coverage organization

Functional coverage đã được tách khỏi `tb/env/ibex_env.sv` sang:

```text
tb/coverage/ibex_coverage_collector.sv
```

`ibex_env.sv` hiện giữ environment, scoreboard, instantiate và connect coverage collector. `ibex_coverage_collector.sv` chứa các covergroup cho:

- vplan coverage
- RVFI retired instruction coverage
- memory transaction coverage
- IRQ/control coverage
- 7 group user testplan coverage:
  - `single_instr_cg`
  - `exception_illegal_cg`
  - `lsu_corner_cg`
  - `branch_jump_cg`
  - `csr_priv_cg`
  - `interrupt_debug_cg`
  - `pipeline_hazard_cg`

### Functional coverage documentation

Functional coverage details are documented in:

```text
docs/functional_coverage_guide.md
```

Coverage collector source:

```text
tb/coverage/ibex_coverage_collector.sv
```

## 7. Cách chạy từng group

```bash
make single-instr
make exception-illegal
make lsu-corner
make branch-jump
make csr-priv
make interrupt-debug
make pipeline-hazard
```

Hoặc dùng scripts:

```bash
scripts/user_plan/run_single_instr.sh
scripts/user_plan/run_exception_illegal.sh
scripts/user_plan/run_lsu_corner.sh
scripts/user_plan/run_branch_jump.sh
scripts/user_plan/run_csr_priv.sh
scripts/user_plan/run_interrupt_debug.sh
scripts/user_plan/run_pipeline_hazard.sh
```

Các biến môi trường như `IBEX_ROOT`, `LOWRISC_IP_DIR`, `QUESTA_UVM_HOME`, `QUESTA_INC`, `PKG_CONFIG_PATH`, `SPIKE_BIN`, `RVDV_PYTHON` vẫn override được từ command line.

## 8. Cách chạy full regression

Directed smoke theo 7 group:

```bash
make user-plan-smoke
```

Directed + random regression đầy đủ hơn:

```bash
make user-plan-full
```

`user-plan-full` hiện chạy:

- 7 directed user testplan tests.
- 20 random RISC-V DV tests.
- Tổng cộng 27 simulation runs nếu tất cả PASS.

Random RISC-V DV tests trong full regression:

| RISC-V DV test | Seeds |
|---|---|
| `riscv_arithmetic_basic_test` | 100, 101, 102, 103, 104 |
| `riscv_rand_instr_test` | 200, 201, 202, 203, 204 |
| `riscv_jump_stress_test` | 300, 301, 302, 303, 304 |
| `riscv_loop_test` | 400, 401, 402, 403, 404 |

Coverage sau `user-plan-full` phản ánh cả directed user testplan và random instruction-stream regression. Đây vẫn chưa phải sign-off coverage closure, nhưng có ý nghĩa hơn so với chỉ 7 directed tests và một vài random seeds.

Random với UVM test override:

```bash
make random RVDV_TEST=riscv_arithmetic_basic_test SEED=100 UVM_TEST=ibex_single_instr_test
```

## 9. Cách merge coverage

```bash
scripts/user_plan/merge_user_plan_coverage.sh
```

Output:

- `build/coverage/user_plan_merged.ucdb`
- `build/reports/user_plan/user_plan_coverage_summary.txt`
- `build/reports/user_plan/user_plan_coverage_detail.txt`
- `build/reports/user_plan/user_plan_merged_ucdb_list.txt`
- `build/reports/user_plan/user_plan_skipped_ucdb_list.txt`
- `build/reports/user_plan/user_plan_run_summary.txt`

Script chỉ merge UCDB có log PASS theo các điều kiện cơ bản:

- Có `RISC-V DV program reported TEST_PASS`
- `UVM_ERROR : 0`
- `UVM_FATAL : 0`
- `Scoreboard checks=... fail=0`

## 10. Coverage hiện tại còn thiếu gì

Các covergroup đã thêm:

- `single_instr_cg`
- `exception_illegal_cg`
- `lsu_corner_cg`
- `branch_jump_cg`
- `csr_priv_cg`
- `interrupt_debug_cg`
- `pipeline_hazard_cg`

Kết quả coverage chính thức của regression mới:

- UCDB merged: `build/coverage/user_plan_merged.ucdb`
- Summary report: `build/reports/user_plan/user_plan_coverage_summary.txt`
- Detail report: `build/reports/user_plan/user_plan_coverage_detail.txt`
- Run summary: `build/reports/user_plan/user_plan_run_summary.txt`
- PASS-only UCDB list: `build/reports/user_plan/user_plan_merged_ucdb_list.txt`

Full regression hiện gồm 7 directed tests và 20 random RISC-V DV tests, tổng cộng 27 simulation runs. Kết quả chạy sạch gần nhất:

- Directed: 7/7 PASS.
- Random RISC-V DV: 20/20 PASS.
- Overall: 27/27 PASS.
- PASS-only UCDB merged: 27.

Coverage sau merge 27 UCDB PASS-only:

| Metric | Value |
|---|---:|
| Total coverage filtered view | 50.46% |
| Assertions | 93.15% |
| Covergroups | 75.70% |
| Covergroup bins | 1101 / 1739 = 63.31% |

Coverage theo covergroup user-plan chính:

| Covergroup | Coverage |
|---|---:|
| `vplan_cg` | 86.66% |
| `rvfi_cg` | 82.94% |
| `mem_cg` | 63.28% |
| `irq_cg` | 50.78% |
| `ctrl_cg` | 73.33% |
| `single_instr_cg` | 96.84% |
| `exception_illegal_cg` | 66.57% |
| `lsu_corner_cg` | 53.76% |
| `branch_jump_cg` | 90.00% |
| `csr_priv_cg` | 86.11% |
| `interrupt_debug_cg` | 65.00% |
| `pipeline_hazard_cg` | 93.12% |

Các gap còn lại:

- Debug entry chưa được cover thật nếu chưa có debug ROM/resume flow và quan sát `debug_mode`/`halt` từ RVFI.
- WFI wakeup chưa được đưa vào firmware mặc định vì cần kiểm soát interrupt timing và cosim alignment kỹ hơn.
- Misaligned LSU exact split transaction chưa được force trong directed firmware; hiện đang cover offset/byte-enable/alignment an toàn.
- Exception cause chi tiết dựa trên firmware self-check `mcause`; coverage UVM hiện chỉ thấy RVFI trap/system instruction, chưa sample trực tiếp `mcause`.
- F015 architectural equivalence trong coverage vẫn là proxy dựa trên RVFI/scoreboard active; sign-off cần thêm scoreboard counter coverage hoặc post-run report.
- `vplan_cg` còn thiếu F012 reset during active transfer và F013 debug request vì chưa tạo reset giữa transaction và chưa có debug entry thật.
- Final merge hiện không còn warning source-code mismatch sau khi rerun `make smoke` với source SVA mới.

## 11. Debug khi fail

Xem log chính:

```bash
less build/logs/<test>_<seed>.log
```

Xem Spike log:

```bash
less build/logs/spike_<test>_<seed>.log
```

Xem trace:

```bash
less build/trace_core_00000000.log
```

Các lỗi cần phân loại:

- `RISC-V DV program reported TEST_FAIL`: firmware self-check fail.
- `Spike cosim mismatch`: DUT/Spike architectural mismatch hoặc firmware trap/interrupt flow không khớp expectation.
- SVA error: protocol/checker fail, không được tắt checker để che lỗi.
- Timeout: firmware không ghi signature hoặc IRQ/trap flow bị treo.

## 12. TODO tiếp theo

1. Bổ sung debug ROM/program nếu muốn đóng debug coverage thật.
2. Thêm WFI wake test sau khi IRQ timing ổn định.
3. Thêm directed misaligned LSU nếu Ibex config/Spike cosim expectation đã rõ.
4. Thêm coverage trực tiếp cho `mcause`/`mepc` nếu mở rộng RVFI monitor hoặc firmware signature.
5. Chạy nhiều seed RISC-V DV hơn cho F014.
6. Thêm post-run checker để đưa scoreboard checks/pass/fail vào regression summary.

## Coverage-driven improvement pass

Regression 27-run trước improvement có các nhóm thấp:

| Coverage group | Before | Improvement added | Expected effect |
|---|---:|---|---|
| `lsu_corner_cg` | 53.76% | `lsu_stress.S`, `ibex_lsu_stress_test` | More byte/half/word, byte-lane offset, back-to-back LSU and long latency bins |
| `mem_cg` | 63.28% | `lsu_stress.S`, byte-enable based lane decode | More dmem transaction alignment/latency bins |
| `irq_cg` | 50.78% | `irq_wfi_stress.S`, `ibex_irq_wfi_stress_test` | Timer/external/fast IRQ pulse bins and fast IRQ line bins |
| `interrupt_debug_cg` | 65.00% | `irq_wfi_stress.S`, `debug_stress.S` | WFI/software IRQ wake path and debug request pulse coverage |
| `exception_illegal_cg` | 66.57% | `exception_stress.S` | More illegal instruction, illegal CSR, ECALL/EBREAK and MRET trap-flow samples |
| `ctrl_cg` | 73.33% | `debug_stress.S`, `reset_active_stress.S` | Debug request pulse, reset after active traffic and alternate control values |

New directed firmware:

- `firmware/user_tests/lsu_stress.S`
- `firmware/user_tests/exception_stress.S`
- `firmware/user_tests/irq_wfi_stress.S`
- `firmware/user_tests/debug_stress.S`
- `firmware/user_tests/reset_active_stress.S`

New UVM tests:

- `ibex_lsu_stress_test`
- `ibex_exception_stress_test`
- `ibex_irq_wfi_stress_test`
- `ibex_debug_stress_test`
- `ibex_reset_active_stress_test`

New Make targets:

```bash
make lsu-stress
make exception-stress
make irq-wfi-stress
make debug-stress
make reset-active-stress
make coverage-closure-smoke
make coverage-closure-full
```

`coverage-closure-smoke` includes only the stable closure tests by default:

- `lsu-stress`
- `exception-stress`
- `irq-wfi-stress`

`debug-stress` and `reset-active-stress` are kept as explicit targets first. `debug-stress` only claims `debug_req` pulse coverage; it does not close debug entry or DRET. `reset-active-stress` exercises reset after activity, but should stay separate if it is unstable in a local simulator run.

Coverage model adjustment:

- LSU/memory byte-lane offset is now decoded from actual byte-enable when the bus address is word-aligned. This matches the Ibex data bus protocol, where sub-word address lane information is represented by `data_be_o` even when `data_addr_o` is aligned.
- The LSU/memory lane coverpoints now use explicit lane bins `0..3` instead of Questa auto-binning the full 32-bit expression return value. This fixes an over-broad coverage model; it does not mark unobserved events as covered.

Coverage after this improvement pass, from `make coverage-closure-full` with 30/30 PASS and PASS-only UCDB merge:

| Coverage item | Before | After |
|---|---:|---:|
| Total coverage filtered view | 50.46% | 53.25% |
| Assertions | 93.15% | 93.15% |
| Covergroups | 75.70% | 82.41% |
| Covergroup bins | 63.31% | 69.22% |
| `mem_cg` | 63.28% | 71.61% |
| `lsu_corner_cg` | 53.76% | 70.68% |
| `irq_cg` | 50.78% | 83.20% |
| `interrupt_debug_cg` | 65.00% | 80.00% |
| `exception_illegal_cg` | 66.57% | 70.85% |
| `ctrl_cg` | 73.33% | 73.33% |

Result summary:

- Directed regression: 7/7 PASS.
- Coverage-closure stress regression: 3/3 PASS (`lsu_stress`, `exception_stress`, `irq_wfi_stress`).
- Random RISC-V DV regression: 20/20 PASS.
- Merged UCDB count: 30 PASS-only UCDBs.

Coverage holes that still must not be faked:

- Debug entry and DRET require a real debug ROM/resume flow and RVFI/debug observation.
- NMI requires a dedicated handler because it is non-maskable.
- Memory error and misaligned split transaction closure require trap handlers and cosim expectation review.

## Coverage-driven improvement pass 2

Pass 2 targeted the remaining holes after the 30-run closure regression:

| Coverage item | Before pass 2 |
|---|---:|
| Total coverage filtered view | 53.25% |
| Assertions | 93.15% |
| Covergroups | 82.41% |
| Covergroup bins | 1154 / 1667 = 69.22% |
| `exception_illegal_cg` | 70.85% |
| `lsu_corner_cg` | 70.68% |
| `mem_cg` | 71.61% |
| `ctrl_cg` | 73.33% |
| `vplan_cg` | 86.66% |

New pass 2 directed firmware:

- `firmware/user_tests/trap_csr_stress.S`
- `firmware/user_tests/mem_error_stress.S`
- `firmware/user_tests/lsu_latency_stress.S`
- `firmware/user_tests/reset_recovery_stress.S`
- `firmware/user_tests/debug_entry_stress.S`

New pass 2 UVM tests:

- `ibex_trap_csr_stress_test`
- `ibex_mem_error_stress_test`
- `ibex_lsu_latency_stress_test`
- `ibex_reset_recovery_stress_test`
- `ibex_debug_entry_stress_test`

New pass 2 Make targets:

```bash
make trap-csr-stress
make mem-error-stress
make lsu-latency-stress
make reset-recovery-stress
make debug-entry-stress
make coverage-closure-plus
make coverage-closure-experimental
```

Stable pass 2 tests included in `coverage-closure-plus`:

| New test | Target coverage | Result |
|---|---|---|
| `trap_csr_stress.S` | `exception_illegal_cg`, `csr_priv_cg`, trap/mret/vplan exception bins | PASS |
| `mem_error_stress.S` | `mem_cg`, `lsu_corner_cg`, data error/access fault bins | PASS |
| `lsu_latency_stress.S` | `mem_cg`, `lsu_corner_cg`, long latency/back-pressure bins | PASS |
| `reset_recovery_stress.S` | `ctrl_cg`, `vplan_cg`, reset/recovery bins | PASS |

`debug_entry_stress.S` is available as an explicit experimental target. It is not part of `coverage-closure-plus` because debug entry and DRET still require a real debug ROM/resume flow and observable debug-entry evidence. The coverage model must not mark debug entry or DRET covered from a `debug_req` pulse alone.

Coverage after pass 2, from `make coverage-closure-plus` with 34/34 PASS and PASS-only UCDB merge:

| Coverage item | Before pass 2 | After pass 2 |
|---|---:|---:|
| Total coverage filtered view | 53.25% | 53.86% |
| Assertions | 93.15% | 93.15% |
| Covergroups | 82.41% | 84.65% |
| Covergroup bins | 69.22% | 70.24% |
| `rvfi_cg` | 83.75% | 84.44% |
| `mem_cg` | 71.61% | 79.16% |
| `single_instr_cg` | 96.84% | 96.87% |
| `exception_illegal_cg` | 70.85% | 75.14% |
| `lsu_corner_cg` | 70.68% | 77.68% |
| `branch_jump_cg` | 90.00% | 90.00% |
| `csr_priv_cg` | 88.88% | 88.88% |
| `interrupt_debug_cg` | 80.00% | 80.00% |
| `pipeline_hazard_cg` | 93.12% | 93.75% |
| `irq_cg` | 83.20% | 83.20% |
| `ctrl_cg` | 73.33% | 73.33% |
| `vplan_cg` | 86.66% | 93.33% |

Run summary for pass 2:

- Directed regression: 7/7 PASS.
- Coverage-closure stress regression: 3/3 PASS.
- Coverage-closure pass2 regression: 4/4 PASS.
- Random RISC-V DV regression: 20/20 PASS.
- Overall: 34/34 PASS.
- Merged UCDB count: 34 PASS-only UCDBs.

Remaining holes after pass 2:

- `ctrl_cg` is still 73.33%; the reset recovery test PASSes, but the current control covergroup still does not expose more granular reset-during-imem-pending and reset-during-dmem-pending bins.
- Debug entry and DRET remain unclosed until a real debug ROM/resume flow is integrated and observed.
- Instruction fetch error injection is not part of the stable closure target yet.
- Code coverage remains limited by the standalone testbench configuration and still is not sign-off closure.
