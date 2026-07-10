# Verify_RISC_Ibex-main UVM Report

Ngày cập nhật: 2026-07-10

## 1. Mục tiêu của UVM này

`Verify_RISC_Ibex-main` là một testbench UVM độc lập cho Ibex core. Nó không dùng lại trực tiếp UVM environment gốc trong `dv/uvm/core_ibex` của Ibex DV, nhưng vẫn dùng Ibex RTL, RISC-V DV generator, GCC/objcopy, Questa, và Spike cosim API của lowRISC.

Flow chính:

```text
Directed/RISC-V DV program
  -> GCC/objcopy
  -> binary .bin
  -> Questa UVM simulation
  -> Ibex RTL retires instructions
  -> RVFI monitor captures retired instruction
  -> Spike cosim is stepped as golden model
  -> scoreboard reports PASS/FAIL
  -> UCDB coverage is saved
```

Vì vậy Spike vẫn là golden model, nhưng cách tích hợp UVM/scoreboard là của riêng `Verify_RISC_Ibex-main`, không phải `ibex_cosim_agent` gốc của Ibex DV.

## 2. Cấu trúc UVM chính

Các file quan trọng:

| Thành phần | File | Vai trò |
|---|---|---|
| UVM package | `tb/pkg/ibex_uvm_pkg.sv` | Include toàn bộ agent/env/tests và DPI header |
| Environment | `tb/env/ibex_env.sv` | Tạo agent, scoreboard, coverage collector |
| Memory agent | `tb/mem_agent/ibex_mem_agent.sv` | Phản hồi instruction/data memory transaction |
| Control agent | `tb/ctrl_agent/ibex_ctrl_agent.sv` | Reset, debug request, fetch enable |
| IRQ agent | `tb/irq_agent/ibex_irq_agent.sv` | Software/timer/external/fast/NMI interrupt |
| RVFI agent | `tb/rvfi_agent/ibex_rvfi_agent.sv` | Monitor retired instruction từ RVFI |
| Tests | `tb/tests/ibex_tests.sv` | Directed UVM tests |
| Top | `tb/top/ibex_tb_top.sv` | Instantiate Ibex DUT, interfaces, SVA |
| DPI wrapper | `tb/dpi/ibex_spike_dpi.cc` | Tạo SpikeCosim và expose DPI-C |
| SVA | `tb/assertions/ibex_protocol_sva.sv` | Protocol/RVFI assertions |

## 3. Scoreboard và Spike cosim

Scoreboard chính là `ibex_spike_scoreboard` trong `tb/env/ibex_env.sv`.

Nhiệm vụ:

1. Khi reset deassert, scoreboard gọi `ibex_spike_cosim_init(...)`.
2. Binary được load vào memory model của Spike.
3. Khi data memory transaction hoàn tất, scoreboard gọi `riscv_cosim_notify_dside_access(...)`.
4. Khi DUT retire instruction qua RVFI, scoreboard gọi `riscv_cosim_step(...)`.
5. Nếu Spike và DUT mismatch, scoreboard báo `UVM_FATAL`.
6. Nếu program ghi test signature PASS, scoreboard trigger done event.

Điểm giống Ibex DV gốc:

- Đều dùng Spike làm golden model.
- Đều dùng RVFI retired instruction để lockstep.
- Đều báo fail khi Spike/DUT mismatch.

Điểm khác Ibex DV gốc:

- UVM này tự viết `ibex_spike_scoreboard`.
- UVM này tự viết agents riêng cho memory/control/IRQ/RVFI.
- Không dùng lại `common/ibex_cosim_agent` của Ibex DV.

## 4. Testplan của Verify_RISC_Ibex-main

Testplan nằm trong `docs/vplan.md`, gồm 15 feature:

| ID | Feature |
|---|---|
| F001 | Reset vector và bootstrap |
| F002 | Instruction bus protocol |
| F003 | Data load/store, byte enable |
| F004 | RV32I arithmetic/logical |
| F005 | M extension |
| F006 | C extension |
| F007 | Branch/jump control flow |
| F008 | Illegal/ECALL/EBREAK traps |
| F009 | Interrupt entry/return |
| F010 | CSR và privilege modes |
| F011 | Memory back-pressure |
| F012 | Reset during active transfer |
| F013 | Debug request |
| F014 | Constrained-random ISA stream |
| F015 | Architectural equivalence |

Mục tiêu coverage trong testplan:

| Metric | Target |
|---|---:|
| Functional/V-plan | 100% |
| Line | >= 95% |
| Branch | >= 90% |
| Toggle | >= 85% |
| FSM state | 100% |
| FSM transition | >= 95% |
| Assertion triggered | 100% |

## 5. Functional coverage hiện tại

Functional coverage được định nghĩa trong `ibex_coverage_collector` tại `tb/env/ibex_env.sv`.

Sau chỉnh sửa, coverage gồm 5 covergroup:

| Covergroup | Nội dung |
|---|---|
| `vplan_cg` | Hit/miss trực tiếp cho F001-F015 |
| `rvfi_cg` | Opcode, compressed, ALU, MUL/DIV, branch, CSR/system, trap, interrupt, debug, mode, register, PC delta |
| `mem_cg` | Imem/dmem, read/write, byte enable, size, alignment, latency, error, misaligned, M-mode access |
| `irq_cg` | Software/timer/external/fast/NMI interrupt |
| `ctrl_cg` | Reset, debug request, fetch_enable, mcounteren_writable |

Các điểm coverage quan trọng:

- `rvfi_cg` dựa trên instruction đã retire, nên phản ánh instruction thực sự chạy qua DUT.
- `mem_cg` sample cả instruction memory và data memory transaction.
- `irq_cg` chỉ tăng khi IRQ agent thực sự kích interrupt.
- `vplan_cg` giúp nhìn nhanh testplan feature nào đã được hit.

## 6. Sửa đổi đã thực hiện để chạy random

Khi chạy random lần đầu, RISC-V DV generation fail ở bước GCC do toolchain hiện tại không hỗ trợ:

```text
-misa-spec=2.2
```

Đã sửa `scripts/gen_riscv_dv.py` để mặc định dùng:

```text
-mno-strict-align
```

và cho phép override bằng biến môi trường:

```bash
VERIFY_RISCV_DV_GCC_OPTS="<gcc opts>"
```

Lý do sửa: đây là khác biệt version GCC, không phải lỗi DUT hay UVM. Sau khi bỏ option không tương thích, RISC-V DV generation và simulation chạy thành công.

## 7. Kết quả compile và smoke sau khi sửa coverage

Command:

```bash
make smoke \
  IBEX_ROOT=/home/quan/work/ibex \
  LOWRISC_IP_DIR=/home/quan/work/ibex/vendor/lowrisc_ip \
  QUESTA_UVM_HOME=/opt/questasim/questasim/uvm-1.2 \
  QUESTA_INC=/opt/questasim/questasim/include \
  PKG_CONFIG_PATH=/opt/riscv-spike/lib/pkgconfig \
  SPIKE_BIN=/opt/riscv-spike/bin/spike
```

Kết quả:

```text
RISC-V DV program reported TEST_PASS
UVM_ERROR : 0
UVM_FATAL : 0
Scoreboard checks=22 pass=22 fail=0
Spike matched 22 instructions
```

Functional coverage:

```text
VPLAN = 66.67%
RVFI  = 33.85%
MEM   = 45.01%
IRQ   = 0.00%
CTRL  = 73.33%
```

UCDB summary:

```text
Covergroups: 5
Covergroup bins: 867
Hits: 124
Misses: 743
Covergroups coverage: 43.77%
Covergroup bins coverage: 14.30%
```

Artifacts:

```text
build/logs/ibex_smoke_test_1.log
build/coverage/ibex_smoke_test_1.ucdb
build/reports/ibex_smoke_test_1_coverage_summary_after_fcov_edit.txt
```

Nhận xét:

- Smoke PASS sạch.
- Spike cosim khớp DUT.
- Coverage thấp là bình thường vì smoke chỉ chạy program rất ngắn.
- IRQ bằng 0 vì smoke không kích interrupt.

## 8. Kết quả random test

Command:

```bash
make random \
  RVDV_TEST=riscv_arithmetic_basic_test \
  SEED=100 \
  IBEX_ROOT=/home/quan/work/ibex \
  LOWRISC_IP_DIR=/home/quan/work/ibex/vendor/lowrisc_ip \
  QUESTA_UVM_HOME=/opt/questasim/questasim/uvm-1.2 \
  QUESTA_INC=/opt/questasim/questasim/include \
  PKG_CONFIG_PATH=/opt/riscv-spike/lib/pkgconfig \
  SPIKE_BIN=/opt/riscv-spike/bin/spike \
  RVDV_PYTHON=/home/quan/work/ibex/.venv/bin/python
```

Test:

```text
RISC-V DV test: riscv_arithmetic_basic_test
Seed: 100
UVM test: ibex_smoke_test
Generated binary: build/riscv_dv/riscv_arithmetic_basic_test_100/test.bin
Binary size: about 80 KB
```

Kết quả simulation:

```text
RISC-V DV program reported TEST_PASS
UVM_ERROR : 0
UVM_FATAL : 0
Errors: 0
Warnings: 0
Scoreboard checks=10098 pass=10098 fail=0
Spike matched 10097 instructions
```

Functional coverage:

```text
VPLAN = 86.67%
RVFI  = 63.63%
MEM   = 45.09%
IRQ   = 0.00%
CTRL  = 73.33%
```

UCDB summary:

```text
Covergroups: 5
Coverpoints/Crosses: 76
Covergroup bins: 867
Hits: 306
Misses: 561
Covergroups coverage: 53.74%
Covergroup bins coverage: 35.29%
Total coverage filtered view: 53.74%
```

Artifacts:

```text
build/riscv_dv/riscv_arithmetic_basic_test_100/test.bin
build/logs/riscv_arithmetic_basic_test_100.log
build/logs/spike_ibex_smoke_test_100.log
build/coverage/riscv_arithmetic_basic_test_100.ucdb
build/reports/riscv_arithmetic_basic_test_100_coverage_summary.txt
```

## 9. Nhận xét về random result

Random test seed 100 là một kết quả tốt cho sanity/random bring-up:

- Program dài hơn smoke đáng kể.
- DUT và Spike khớp trên hơn 10k scoreboard checks.
- Không có `UVM_ERROR` hoặc `UVM_FATAL`.
- VPLAN tăng từ 66.67% lên 86.67%.
- RVFI coverage tăng từ 33.85% lên 63.63%.
- Covergroup bins tăng từ 14.30% lên 35.29%.

Nhưng kết quả này chưa đủ để nói testplan đã cover tốt:

- `IRQ = 0.00%`, nghĩa là F009 chưa được exercise.
- Memory coverage chỉ khoảng 45%, chưa stress đủ load/store, alignment, byte enable, latency/error.
- Debug request coverage chưa đầy đủ nếu chưa chạy debug-oriented test.
- Trap/exception coverage còn phụ thuộc chương trình random có sinh ECALL/EBREAK/illegal hay không.
- Đây mới là một seed random arithmetic, chưa đại diện cho random regression.

## 10. Kết quả directed cũ trước khi sửa coverage collector

Trước khi mở rộng coverage collector, đã chạy các directed tests:

| Test | Seed | Result | Scoreboard |
|---|---:|---|---|
| `ibex_smoke_test` | 1 | PASS | 22/22 |
| `ibex_waitstate_test` | 2 | PASS | 20/20 |
| `ibex_reset_test` | 3 | PASS | 32/32 |

Coverage log lúc đó dùng format cũ:

```text
Functional coverage: RVFI=39.75% MEM=43.92% IRQ=0.00%
Functional coverage: RVFI=39.75% MEM=41.15% IRQ=0.00%
```

Các run này vẫn có giá trị PASS/FAIL, nhưng coverage format chưa phản ánh `vplan_cg` và `ctrl_cg` mới. Nếu muốn báo cáo coverage thống nhất theo collector mới, nên rerun lại directed tests này.

## 11. Đánh giá hiện trạng

Trạng thái hiện tại:

```text
Compile: PASS
Smoke: PASS
Random arithmetic seed 100: PASS
Spike cosim: hoạt động
Functional coverage mới: hoạt động và được ghi vào UCDB
```

Mức độ tin cậy:

- Đủ tốt để xác nhận UVM standalone có thể build/run với Ibex RTL hiện tại.
- Đủ tốt để xác nhận Spike golden model được dùng đúng trong scoreboard.
- Đủ tốt để bắt đầu mở rộng regression theo testplan.
- Chưa đủ cho sign-off hoặc coverage closure.

## 12. Việc còn thiếu

Các phần cần bổ sung để bám sát testplan hơn:

1. Chạy lại directed suite với coverage collector mới:

```bash
make run TEST=ibex_waitstate_test SEED=2 BIN=build/firmware/smoke.bin
make run TEST=ibex_reset_test SEED=3 BIN=build/firmware/smoke.bin
make run TEST=ibex_irq_test SEED=4 BIN=build/firmware/smoke.bin
```

2. Chạy thêm random tests:

```bash
make random RVDV_TEST=riscv_rand_instr_test SEED=101
make random RVDV_TEST=riscv_jump_stress_test SEED=102
make random RVDV_TEST=riscv_loop_test SEED=103
```

3. Tạo directed binaries hoặc UVM sequences cho:

- illegal instruction
- ECALL/EBREAK
- CSR access
- WFI wakeup
- debug request
- memory error
- misaligned exact patterns

4. Merge UCDB từ các run PASS:

```bash
vcover merge -out build/coverage/merged_user_report.ucdb build/coverage/*.ucdb
vcover report -summary -cvg -output build/reports/merged_user_report_summary.txt build/coverage/merged_user_report.ucdb
vcover report -details -zeros -cvg -output build/reports/merged_user_report_detail.txt build/coverage/merged_user_report.ucdb
```

5. Không merge coverage từ run FAIL vào sign-off database.

## 13. Kết luận

`Verify_RISC_Ibex-main` hiện là một UVM standalone có kiến trúc đầy đủ ở mức cơ bản: env, agents, scoreboard, Spike cosim, SVA, coverage collector, directed tests và random RISC-V DV flow.

Run random `riscv_arithmetic_basic_test` seed 100 đã chứng minh:

- RISC-V DV generation hoạt động sau khi bỏ option GCC không tương thích.
- Generated binary chạy được trên DUT.
- Spike golden model khớp DUT.
- Test PASS sạch.
- Functional coverage mới được sample và lưu vào UCDB.

Điểm yếu lớn nhất hiện tại là coverage chưa đóng ở các nhóm IRQ, debug, trap/exception, CSR, memory corner. Để tiến tới coverage hợp lý theo testplan, cần chạy thêm directed tests và random regression nhiều seed hơn.
