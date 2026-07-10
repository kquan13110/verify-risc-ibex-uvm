# Functional Coverage Guide

## 1. Mục tiêu functional coverage

Functional coverage dùng để đo xem các feature/corner trong testplan đã được exercise hay chưa. Khác với code coverage, functional coverage được định nghĩa theo ý đồ kiểm chứng.

Trong UVM standalone này, functional coverage tập trung vào Ibex architectural behavior, memory transaction, interrupt/control event và 7 group user testplan:

1. Single instruction - all supported ISA
2. Exception / Illegal
3. Memory / LSU corner
4. Branch / Jump corner
5. CSR / Privileged
6. Interrupt / Debug
7. Pipeline / Hazard

Code coverage đo RTL line/branch/toggle/FSM có chạy qua hay không. Functional coverage đo các scenario testplan như instruction type, trap, CSR, LSU corner, branch/jump, interrupt/debug và pipeline hazard.

## 2. Vị trí source code coverage

Coverage source file:

```text
tb/coverage/ibex_coverage_collector.sv
```

Environment connection:

```text
tb/env/ibex_env.sv
```

Environment configuration:

```text
tb/env/ibex_env_cfg.sv
```

Package/include:

```text
tb/pkg/ibex_uvm_pkg.sv
```

`ibex_env.sv` instantiate và connect coverage collector. `ibex_coverage_collector.sv` chứa covergroup, coverpoint, cross coverage và helper decode functions. Package include order là agent classes, `ibex_env_cfg.sv`, `ibex_coverage_collector.sv`, `ibex_env.sv`, rồi test classes.

## 3. Nguồn sample coverage

1. RVFI retired instruction

   Instruction thật sự đã retire từ DUT. Nguồn này dùng cho opcode, instruction class, branch/jump, trap, CSR và pipeline dependency pattern.

2. Memory transaction monitor

   Instruction memory và data memory transaction. Nguồn này dùng cho load/store, byte enable, latency, error, alignment và memory back-pressure.

3. IRQ/control monitor

   IRQ event, debug request, reset, fetch enable và control event.

4. Scoreboard/Spike-related state

   `vplan_cg` có proxy `f015_arch_equivalence`, được hit khi RVFI/scoreboard path có retired architectural checks. Spike scoreboard vẫn là checker correctness chính.

Ưu tiên sample từ RVFI vì RVFI phản ánh instruction đã thực sự retire, tránh cover nhầm instruction bị flush hoặc wrong-path.

## 4. Danh sách covergroup

| Covergroup | Mục tiêu | Nguồn sample |
|---|---|---|
| `vplan_cg` | Theo dõi feature-level F001-F015 | RVFI/mem/ctrl/IRQ |
| `rvfi_cg` | Instruction retire, opcode, trap, mode, PC delta | RVFI |
| `mem_cg` | Instruction/data memory transaction | Memory monitor |
| `irq_cg` | Software/timer/external/fast/NMI interrupt | IRQ monitor |
| `ctrl_cg` | Reset, debug_req, fetch_enable, control event | Control monitor |
| `single_instr_cg` | Single instruction/all ISA group | RVFI |
| `exception_illegal_cg` | Illegal/trap/exception group | RVFI/trap |
| `lsu_corner_cg` | Load/store/byte enable/alignment/latency/error | Memory monitor |
| `branch_jump_cg` | Branch/jump/taken/not-taken/PC delta | RVFI |
| `csr_priv_cg` | CSR/system/privileged behavior | RVFI/CSR-related instruction |
| `interrupt_debug_cg` | IRQ/debug entry/event coverage | IRQ/control/RVFI |
| `pipeline_hazard_cg` | Dependency/hazard/PC/order pattern | RVFI/memory latency |

## 5. Coverage theo 7 group user testplan

| User testplan group | Directed firmware | UVM test | Covergroup |
|---|---|---|---|
| Single instruction | `firmware/user_tests/single_instr_rv32i.S` | `ibex_single_instr_test` | `single_instr_cg` |
| Exception / Illegal | `firmware/user_tests/exception_illegal.S` | `ibex_exception_illegal_test` | `exception_illegal_cg` |
| Memory / LSU | `firmware/user_tests/lsu_corner.S` | `ibex_lsu_corner_test` | `lsu_corner_cg` |
| Branch / Jump | `firmware/user_tests/branch_jump_corner.S` | `ibex_branch_jump_test` | `branch_jump_cg` |
| CSR / Privileged | `firmware/user_tests/csr_privileged.S` | `ibex_csr_priv_test` | `csr_priv_cg` |
| Interrupt / Debug | `firmware/user_tests/interrupt_debug.S` | `ibex_interrupt_debug_test` | `interrupt_debug_cg` |
| Pipeline / Hazard | `firmware/user_tests/pipeline_hazard.S` | `ibex_pipeline_hazard_test` | `pipeline_hazard_cg` |

## 6. Chi tiết từng covergroup

### `vplan_cg`

Mục tiêu:

- Theo dõi feature-level coverage F001-F015.
- Gom các event lớn từ RVFI, memory, IRQ và control monitor thành view testplan.

Các coverpoint:

- F001 reset/bootstrap
- F002 imem protocol
- F003 dmem load/store
- F004 RV32I ALU
- F005 M extension
- F006 C extension
- F007 branch/jump
- F008 trap/exception
- F009 interrupt
- F010 CSR/privilege
- F011 memory back-pressure
- F012 reset during active transfer
- F013 debug request
- F014 random ISA stream
- F015 architectural equivalence

Ý nghĩa:

`vplan_cg` cho biết feature lớn trong verification plan đã được exercise hay chưa. Một số bin như F012/F013 yêu cầu stimulus đặc biệt, không được fake hit nếu reset/debug event thật chưa xảy ra.

### `rvfi_cg`

Mục tiêu:

- Đo instruction thật sự retire qua RVFI.
- Cover opcode class, compressed instruction, M extension, branch, CSR/system, trap, interrupt, mode, register index và PC delta.

Các loại coverpoint:

- `opcode`: LUI, AUIPC, JAL, JALR, branch, load, store, OP-IMM, OP, FENCE, SYSTEM, other 32-bit, compressed.
- `compressed`, `compressed_quadrant`, `compressed_funct3`.
- `alu_funct3`, `alu_sub_sra_bit`, `muldiv_funct3`.
- `branch_funct3`, `csr_funct3`, `system_kind`.
- `trap`, `intr`, `halt`, `debug_req`, `debug_mode`, `rf_wr_suppress`, `mode`.
- `rd`, `rs1`, `rs2`.
- RVFI memory access kind, memory alignment/size.
- PC delta and branch/jump PC delta.
- Crosses: opcode/trap, opcode/rd, compressed/trap, mode/trap, mode/intr, csr/mode, branch/delta.

Ý nghĩa:

Đây là covergroup architectural chính. Nó phản ánh instruction đã commit, nên an toàn hơn việc decode instruction fetch chưa chắc đã retire.

### `mem_cg`

Mục tiêu:

- Đo protocol-level memory transaction của imem và dmem.
- Cover direction, byte enable, access size, alignment, latency, error và misaligned flags.

Các loại coverpoint:

- `bus_kind`: imem hoặc dmem.
- `direction`: read/write.
- `byte_enable`: byte lanes, halfword lanes, word, split/other.
- `access_size`, `alignment`, `latency`, `error`.
- `misaligned_first`, `misaligned_second`, `misaligned_first_saw_error`, `m_mode_access`.
- Crosses: direction/byte-enable, bus/latency, size/alignment, error/bus, misaligned/error.

Ý nghĩa:

`mem_cg` giúp đánh giá memory traffic thực sự trên interface, bao gồm delay và error path nếu test kích được.

### `irq_cg`

Mục tiêu:

- Đo các interrupt source được IRQ monitor quan sát.

Các loại coverpoint:

- Software interrupt.
- Timer interrupt.
- External interrupt.
- Fast interrupt và fast IRQ line id.
- NMI.
- Any IRQ.
- Cross giữa các loại IRQ.

Ý nghĩa:

Covergroup này cho biết UVM đã thật sự pulse các IRQ source nào. Việc IRQ pulse chưa đồng nghĩa core đã trap; trap entry được theo dõi thêm ở `interrupt_debug_cg` và RVFI.

### `ctrl_cg`

Mục tiêu:

- Đo control monitor event như reset, debug request và fetch enable.

Các loại coverpoint:

- `reset_state`: asserted/deasserted.
- `debug_req`.
- `fetch_enable`: default, disabled, other.
- `mcounteren_writable`: default, none, all, other.
- Cross reset/debug.

Ý nghĩa:

`ctrl_cg` dùng cho control stimulus và một phần vplan F012/F013. Debug coverage không được coi là đóng nếu chỉ pulse `debug_req` mà không thấy debug entry thật.

### `single_instr_cg`

Mục tiêu:

- Đo coverage của các instruction class chính.
- Kiểm tra các instruction đã retire thật qua RVFI.

Các loại coverpoint:

- `instr_class`: R-type, I-type, load, store, branch, JAL, JALR, LUI, AUIPC, SYSTEM, compressed.
- R-type `funct3` và I-type `funct3`.
- `rd_index`, `rs1_index`, `rs2_index`, bao gồm x0.
- M extension.
- C extension.
- Cross instruction class với destination register index.

Ý nghĩa:

Covergroup này cho biết directed/random tests đã đi qua đủ instruction classes và register-index corner hay chưa.

### `exception_illegal_cg`

Mục tiêu:

- Đo exception/trap/system instruction behavior ở mức RVFI.

Các loại coverpoint:

- `trap_seen`.
- `system_seen`: ECALL, EBREAK, MRET, WFI, DRET, CSR, other system.
- `illegal_like`: trap nhưng không phải system instruction đã decode.
- `trap_pc_delta`.
- Cross trap/system.

Ý nghĩa:

Covergroup này đo trap/illegal path ở mức instruction retire/trap event. `mcause/mepc/mtval` hiện được kiểm bởi firmware self-check, chưa được sample trực tiếp thành coverpoint riêng.

### `lsu_corner_cg`

Mục tiêu:

- Đo load/store corner qua memory monitor.
- Cover byte enable, size, offset, alignment, latency và error.

Các loại coverpoint:

- `bus_kind`: imem/dmem.
- `direction`: load/store-like memory read/write.
- `be`, `size`, `offset`, `aligned`.
- `latency`.
- `error`.
- Cross dmem/size/offset và write byte-enable/offset.

Ý nghĩa:

Nếu `lsu_corner_cg` thấp, cần thêm directed tests cho byte-enable, address offset, misaligned split, latency và memory error.

### `branch_jump_cg`

Mục tiêu:

- Đo branch/jump control-flow đã retire.

Các loại coverpoint:

- `branch_type`: BEQ, BNE, BLT, BGE, BLTU, BGEU.
- JAL seen.
- JALR seen.
- PC delta: sequential 32-bit, sequential 16-bit, backward, forward, same/other.
- Compressed control instruction.
- Cross branch type với PC delta.

Ý nghĩa:

Covergroup này cho biết branch/jump test đã tạo được taken/not-taken-like PC movement, forward/backward branch và jump target behavior.

### `csr_priv_cg`

Mục tiêu:

- Đo CSR/system/privileged behavior qua RVFI.

Các loại coverpoint:

- CSR op: CSRRW, CSRRS, CSRRC, CSRRWI, CSRRSI, CSRRCI.
- CSR immediate/register operation.
- System kind: ECALL, EBREAK, MRET, WFI, DRET, CSR.
- Privilege mode.
- Trap.
- Cross CSR op với mode.

Ý nghĩa:

Covergroup này đo instruction class CSR và privileged/system flow. WFI và DRET hiện là coverage holes nếu chưa có firmware/debug flow tương ứng.

### `interrupt_debug_cg`

Mục tiêu:

- Đo interrupt/debug event ở mức stimulus và observed architectural effect.

Các loại coverpoint:

- Software interrupt.
- Timer interrupt.
- External interrupt.
- Fast interrupt.
- NMI.
- Interrupt trap entry.
- Interrupt handler return bằng MRET.
- Debug request pulse.
- Debug entry.
- DRET.

Ý nghĩa:

Covergroup này phân biệt IRQ pulse với IRQ trap entry. Debug entry chỉ nên hit khi có debug-related event thật từ DUT/RVFI/control monitor, không chỉ vì test pulse `debug_req`.

### `pipeline_hazard_cg`

Mục tiêu:

- Đo hazard/dependency proxy từ retired instruction stream và PC pattern.

Các loại coverpoint:

- Back-to-back ALU dependency.
- Load-use dependency.
- Store-after-ALU dependency.
- Branch-after-ALU dependency.
- Back-to-back branch/jump.
- Back-to-back load/store.
- PC delta.
- Cross dependency với PC delta.

Ý nghĩa:

Covergroup này không bind sâu vào internal pipeline signal. Nó dùng RVFI instruction order, register dependency và PC movement làm proxy cho pipeline/hazard scenarios.

## 7. Cách chạy coverage

Regression cơ bản:

```bash
cd /home/quan/work/ibex/dv/uvm/core_ibex/Verify_RISC_Ibex-main

export PATH=/opt/questasim/questasim/linux_x86_64:$PATH
export LD_PRELOAD=/usr/lib/x86_64-linux-gnu/libstdc++.so.6
export LD_LIBRARY_PATH=/usr/lib/x86_64-linux-gnu:/opt/riscv-spike/lib:${LD_LIBRARY_PATH:-}

make user-plan-smoke
scripts/user_plan/merge_user_plan_coverage.sh
scripts/user_plan/summarize_user_plan.sh
```

Regression đầy đủ hơn:

```bash
make user-plan-full
scripts/user_plan/merge_user_plan_coverage.sh
scripts/user_plan/summarize_user_plan.sh
```

`make user-plan-full` hiện bao gồm:

- 7 directed user testplan tests.
- 20 random RISC-V DV tests.
- Tổng cộng 27 simulation runs nếu tất cả PASS.

Random RISC-V DV tests:

| RISC-V DV test | Seeds |
|---|---|
| `riscv_arithmetic_basic_test` | 100, 101, 102, 103, 104 |
| `riscv_rand_instr_test` | 200, 201, 202, 203, 204 |
| `riscv_jump_stress_test` | 300, 301, 302, 303, 304 |
| `riscv_loop_test` | 400, 401, 402, 403, 404 |

Coverage sau `user-plan-full` phản ánh cả directed user testplan và random RISC-V DV instruction-stream regression. Nó có ý nghĩa hơn regression cũ chỉ có 7 directed tests và vài random seeds, nhưng vẫn chưa phải sign-off closure.

## 8. File coverage output

Per-test UCDB:

```text
build/coverage/<test_name>_<seed>.ucdb
```

Merged UCDB:

```text
build/coverage/user_plan_merged.ucdb
```

Coverage summary:

```text
build/reports/user_plan/user_plan_coverage_summary.txt
```

Coverage detail:

```text
build/reports/user_plan/user_plan_coverage_detail.txt
```

Run summary:

```text
build/reports/user_plan/user_plan_run_summary.txt
```

## 9. Cách đọc coverage report

Total coverage filtered view:

Coverage tổng hợp theo view/filter hiện tại của Questa.

Assertions:

Tỷ lệ assertion/SVA được cover hoặc pass theo report.

Covergroups:

Tỷ lệ covergroup đạt được.

Covergroup bins:

Số bin đã hit / tổng số bin.

VPLAN coverage:

Feature-level coverage, cho biết các feature lớn F001-F015 đã được hit chưa.

Group coverages:

Cho biết từng nhóm user testplan đã được exercise đến mức nào.

Ví dụ:

- Nếu `lsu_corner_cg` thấp, cần thêm load/store corner, byte-enable, misaligned, latency hoặc error tests.
- Nếu `interrupt_debug_cg` thấp, cần thêm IRQ type, WFI wakeup, debug entry hoặc DRET.
- Nếu `exception_illegal_cg` thấp, cần thêm illegal instruction, ECALL, EBREAK, CSR illegal, `mcause/mepc/mtval` checks.

## 10. Coverage hiện tại sau user-plan-full

Coverage hiện tại được lấy từ full regression mới:

```text
7 directed tests + 20 random RISC-V DV tests = 27 simulation runs
```

Các file nguồn số liệu:

- `build/reports/user_plan/user_plan_run_summary.txt`
- `build/reports/user_plan/user_plan_coverage_summary.txt`
- `build/reports/user_plan/user_plan_coverage_detail.txt`
- `build/reports/user_plan/user_plan_merged_ucdb_list.txt`

Kết quả PASS-only merge gần nhất:

| Metric | Value |
|---|---:|
| Directed tests | 7 / 7 PASS |
| Random RISC-V DV tests | 20 / 20 PASS |
| Overall simulation runs | 27 / 27 PASS |
| PASS-only UCDB merged | 27 |
| Total coverage filtered view | 50.46% |
| Assertions | 93.15% |
| Covergroups | 75.70% |
| Covergroup bins | 1101 / 1739 = 63.31% |

Coverage theo covergroup:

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

Số này thay thế kết quả cũ từ regression 10 UCDB. Nếu rerun sau thay đổi stimulus hoặc coverage model, dùng số trong report mới.

## 11. Coverage holes và hướng cải thiện

| Coverage hole | Nhóm ảnh hưởng | Hướng cải thiện |
|---|---|---|
| Debug entry thật / DRET chưa đầy đủ | Interrupt/Debug | Bổ sung debug flow có xác nhận debug entry và DRET |
| WFI wakeup chưa đầy đủ | CSR/Privileged, Interrupt/Debug | Thêm WFI program + IRQ wakeup |
| Reset during active transfer | VPLAN/control/protocol | Thêm UVM reset sequence khi imem/dmem pending |
| Misaligned LSU split transaction | LSU | Thêm firmware/test kích misaligned half/word |
| `mcause/mepc/mtval` chưa cover trực tiếp sâu | Exception/CSR | Thêm trap handler đọc và check CSR, hoặc mở rộng monitor/signature |
| Random diversity vẫn chưa đủ cho sign-off | Single/Branch/LSU/Pipeline | Chạy thêm RISC-V DV random tests nhiều seed và nhiều test class hơn |
| Memory error chưa sâu | LSU/Exception | Bật data/instr error injection có trap handler |

## 12. Quy tắc khi mở rộng coverage

- Không fake coverage bằng cách set flag thủ công nếu event chưa xảy ra.
- Ưu tiên sample từ RVFI retire, memory monitor, IRQ/control monitor.
- Không xóa bin khó hit chỉ để tăng coverage.
- Không tắt assertion/scoreboard để regression PASS.
- Coverage từ run FAIL không nên merge vào sign-off coverage.
- Mỗi coverage hole cần được đóng bằng test/stimulus/checker tương ứng.

## 13. Liên hệ giữa functional coverage và Spike scoreboard

Spike scoreboard kiểm correctness: DUT có chạy đúng như golden model không.

Functional coverage kiểm completeness: test đã exercise đủ feature/corner chưa.

Một test có thể PASS Spike nhưng coverage vẫn thấp. Do đó PASS không đồng nghĩa với testplan closure.

## 14. Kết luận

Functional coverage của UVM này đã được tổ chức thành coverage collector riêng, sample từ RVFI, memory, IRQ/control và scoreboard-related events. Coverage được ánh xạ theo 7 group user testplan, giúp đánh giá mức độ exercise của từng nhóm directed/random tests. Regression cơ bản đã tạo được merged UCDB và coverage report, nhưng coverage closure sâu hơn vẫn cần thêm directed tests, random seeds và checker cho các corner còn thiếu.

## 15. Coverage-driven improvement pass

Coverage report 27-run trước improvement cho thấy các nhóm thấp nhất là `lsu_corner_cg`, `irq_cg`, `interrupt_debug_cg`, `exception_illegal_cg`, `mem_cg` và `ctrl_cg`.

Các stress tests mới nhắm trực tiếp vào các hole này:

| Stress test | Firmware | Main covergroups targeted |
|---|---|---|
| `lsu-stress` | `firmware/user_tests/lsu_stress.S` | `lsu_corner_cg`, `mem_cg`, `pipeline_hazard_cg` |
| `exception-stress` | `firmware/user_tests/exception_stress.S` | `exception_illegal_cg`, `rvfi_cg`, `csr_priv_cg` |
| `irq-wfi-stress` | `firmware/user_tests/irq_wfi_stress.S` | `irq_cg`, `interrupt_debug_cg`, `exception_illegal_cg` |
| `debug-stress` | `firmware/user_tests/debug_stress.S` | `ctrl_cg`, `interrupt_debug_cg` debug request pulse only |
| `reset-active-stress` | `firmware/user_tests/reset_active_stress.S` | `ctrl_cg`, `vplan_cg` F012 reset-after-activity proxy |

Run stable closure smoke:

```bash
make coverage-closure-smoke
scripts/user_plan/merge_user_plan_coverage.sh
scripts/user_plan/summarize_user_plan.sh
```

Run full baseline plus stable closure stress:

```bash
make coverage-closure-full
```

Important interpretation:

- `lsu_corner_cg` and `mem_cg` now decode byte-lane offset from actual bus byte-enable when Ibex presents an aligned data address. This is protocol-correct for sub-word LSU accesses.
- The lane coverpoints use explicit bins for lanes `0`, `1`, `2` and `3`. This avoids Questa auto-binning an integer helper return across the full 32-bit range, which previously created many non-actionable bins.
- `irq-wfi-stress` pulses timer, external and all fast IRQ lines as real top-level IRQ stimulus, then uses a software IRQ to wake the WFI loop and complete the firmware.
- `debug-stress` is intentionally limited to `debug_req` pulse coverage. It does not claim debug entry or DRET closure.
- NMI, memory error, misaligned split LSU, debug entry and DRET remain deeper holes unless follow-up tests add matching handlers and checker evidence.

Coverage result from `make coverage-closure-full` after this pass:

```text
Overall totals: 30/30 PASS
Merged UCDBs: 30 PASS-only

Total coverage filtered view: 53.25%
Assertions: 93.15%
Covergroups: 82.41%
Covergroup bins: 1154 / 1667 = 69.22%

mem_cg:                 71.61%
lsu_corner_cg:          70.68%
irq_cg:                 83.20%
interrupt_debug_cg:     80.00%
exception_illegal_cg:   70.85%
ctrl_cg:                73.33%
```

Comparison with the 27-run baseline:

| Coverage group | Before | After | Status |
|---|---:|---:|---|
| `lsu_corner_cg` | 53.76% | 70.68% | Improved past target |
| `mem_cg` | 63.28% | 71.61% | Improved past target |
| `irq_cg` | 50.78% | 83.20% | Improved past target |
| `interrupt_debug_cg` | 65.00% | 80.00% | Improved past target |
| `exception_illegal_cg` | 66.57% | 70.85% | Improved, still below 75% target |
| `ctrl_cg` | 73.33% | 73.33% | Unchanged |

## 16. Coverage-driven improvement pass 2

Pass 2 started from the 30-run result:

```text
Overall totals: 30/30 PASS

Total coverage filtered view: 53.25%
Assertions: 93.15%
Covergroups: 82.41%
Covergroup bins: 1154 / 1667 = 69.22%

rvfi_cg:                 83.75%
mem_cg:                  71.61%
exception_illegal_cg:    70.85%
lsu_corner_cg:           70.68%
ctrl_cg:                 73.33%
vplan_cg:                86.66%
```

The pass 2 work added tests for trap CSR checking, targeted data-memory error injection, longer LSU latency/back-pressure, and reset recovery:

| New test | Firmware | Main covergroups targeted |
|---|---|---|
| `trap-csr-stress` | `firmware/user_tests/trap_csr_stress.S` | `exception_illegal_cg`, `csr_priv_cg`, `vplan_cg` |
| `mem-error-stress` | `firmware/user_tests/mem_error_stress.S` | `mem_cg`, `lsu_corner_cg`, `exception_illegal_cg` |
| `lsu-latency-stress` | `firmware/user_tests/lsu_latency_stress.S` | `mem_cg`, `lsu_corner_cg`, `pipeline_hazard_cg` |
| `reset-recovery-stress` | `firmware/user_tests/reset_recovery_stress.S` | `ctrl_cg`, `vplan_cg` |
| `debug-entry-stress` | `firmware/user_tests/debug_entry_stress.S` | experimental debug request/entry exploration |

Run stable pass 2 closure:

```bash
make coverage-closure-plus
```

`coverage-closure-plus` runs the 30-run closure regression and then adds:

- `trap-csr-stress` seed 41
- `mem-error-stress` seed 42
- `lsu-latency-stress` seed 43
- `reset-recovery-stress` seed 44

`debug-entry-stress` remains outside the stable target. A `debug_req` pulse is not enough to claim debug-entry or DRET coverage; those bins require an observed debug entry/resume path.

Coverage result from `make coverage-closure-plus` after pass 2:

```text
Overall totals: 34/34 PASS
Merged UCDBs: 34 PASS-only

Total coverage filtered view: 53.86%
Assertions: 93.15%
Covergroups: 84.65%
Covergroup bins: 1171 / 1667 = 70.24%

rvfi_cg:                 84.44%
mem_cg:                  79.16%
single_instr_cg:         96.87%
exception_illegal_cg:    75.14%
lsu_corner_cg:           77.68%
branch_jump_cg:          90.00%
csr_priv_cg:             88.88%
interrupt_debug_cg:      80.00%
pipeline_hazard_cg:      93.75%
irq_cg:                  83.20%
ctrl_cg:                 73.33%
vplan_cg:                93.33%
```

Comparison with the 30-run baseline:

| Coverage group | Before pass 2 | After pass 2 | Interpretation |
|---|---:|---:|---|
| `exception_illegal_cg` | 70.85% | 75.14% | Trap CSR stress added repeated illegal/system trap flow |
| `lsu_corner_cg` | 70.68% | 77.68% | LSU latency and memory error tests hit additional LSU bins |
| `mem_cg` | 71.61% | 79.16% | Targeted data error and long latency improved memory transaction bins |
| `ctrl_cg` | 73.33% | 73.33% | Reset recovery ran, but current bins do not expose deeper reset-pending cases |
| `vplan_cg` | 86.66% | 93.33% | Trap/memory/reset features improved feature-level coverage |

Remaining holes after pass 2:

- Debug entry and DRET still need a real debug ROM/resume flow and an observable event from DUT/RVFI/control monitor.
- `ctrl_cg` needs finer bins for reset while imem/dmem transactions are pending; the current reset recovery test alone cannot raise bins that do not exist.
- Instruction fetch error injection is not yet part of the stable closure target.
- Code coverage is still far from sign-off: branch, condition, expression and statement coverage need deeper RTL-state-directed tests beyond the current standalone flow.
