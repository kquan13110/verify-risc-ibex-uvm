# Verify_RISC_Ibex Standalone UVM Detail

## 1. Testplan Được Sử Dụng

Testplan chính của UVM này nằm trong:

```text
docs/vplan.md
```

Đây là một verification plan độc lập cho Ibex, không phải testplan YAML của Ibex DV
gốc. Testplan định nghĩa coverage target, feature matrix, directed-test entry
criteria, random regression tier, sign-off tier và danh sách SVA.

## 2. Coverage Target Trong Testplan

`docs/vplan.md` đặt các target sau:

| Metric | Target |
|---|---:|
| Functional/V-plan | 100% |
| Line | >= 95% |
| Branch | >= 90% |
| Toggle | >= 85% |
| FSM state | 100% |
| FSM transition | >= 95% |
| Assertion triggered | 100% |

Các target này là mục tiêu sign-off. Theo report hiện có, environment chưa đạt các
target này.

## 3. Feature Matrix

Testplan chia thành 15 feature:

| ID | Feature | Priority | Test/stimulus dự kiến |
|---|---|---|---|
| F001 | Reset vector và bootstrap | P0 | `ibex_smoke_test`, `ibex_reset_test` |
| F002 | Instruction bus protocol | P0 | smoke + randomized imem wait |
| F003 | Data load/store, byte enable | P0 | `ibex_load_store_test` |
| F004 | RV32I arithmetic/logical | P0 | RISC-V DV `riscv_arithmetic_basic_test` |
| F005 | M extension | P0 | RISC-V DV machine/random tests |
| F006 | C extension | P0 | RISC-V DV machine/random tests |
| F007 | Branch/jump control flow | P0 | RISC-V DV jump/loop tests |
| F008 | Illegal/ECALL/EBREAK traps | P0 | directed binaries + illegal/ebreak tests |
| F009 | Interrupt entry/return | P0 | `ibex_irq_test` + generated IRQ handler |
| F010 | CSR và privilege modes | P1 | RISC-V DV CSR/machine-mode tests |
| F011 | Memory back-pressure | P0 | `ibex_waitstate_test` |
| F012 | Reset during active transfer | P0 | `ibex_reset_test` |
| F013 | Debug request | P1 | `ibex_debug_test` + debug sections |
| F014 | Constrained-random ISA stream | P0 | at least 10 RISC-V DV seeds |
| F015 | Architectural equivalence | P0 | every executable test with Spike cosim |

Quan trọng: feature matrix này là kế hoạch rộng hơn phần test class hiện đã có trong
source. Một số test được nhắc trong vplan như `ibex_load_store_test` và
`ibex_debug_test` chưa thấy được implement trong `tb/tests/ibex_tests.sv`.

## 4. Test Class Hiện Có

Các UVM test class thực sự có trong:

```text
tb/tests/ibex_tests.sv
```

Danh sách hiện có:

| Test class | Mục tiêu |
|---|---|
| `ibex_base_test` | Base test: lấy virtual interfaces, load binary, tạo env, chạy imem/dmem response seq, reset, chờ done/timeout |
| `ibex_smoke_test` | Smoke test cơ bản, không thêm scenario |
| `ibex_waitstate_test` | Tăng grant/response delay để kiểm tra bus back-pressure |
| `ibex_reset_test` | Reset giữa lúc execution |
| `ibex_irq_test` | Random IRQ pulse sequence |

`ibex_irq_test` đã implement nhưng report ghi chưa được tính là P0 pass vì cần chương
trình generated có interrupt handler phù hợp.

## 5. Regression Đã Ghi Trong Report

Report kết quả nằm trong:

```text
reports/directed_tests.md
reports/regression_signoff.md
```

Kết quả đã ghi:

| Nhóm | Kết quả |
|---|---|
| Directed tests | 3/3 PASS |
| `ibex_smoke_test` seed 1 | PASS, scoreboard 22/22 |
| `ibex_waitstate_test` seed 2 | PASS, scoreboard 20/20 |
| `ibex_reset_test` seed 3 | PASS, scoreboard 32/32 across reset |
| RISC-V DV seed 7 | PASS, 10,100 scoreboard checks |
| RISC-V DV seeds 100-109 | 10/10 PASS |
| Ten-seed scoreboard total | 100,968 checks, 0 mismatches |

Sign-off status trong report:

```text
NOT SIGNED OFF
```

Lý do: coverage chưa đạt target và formal P0 properties chưa được prove.

## 6. Coverage Hiện Có Theo Report

Coverage analysis nằm trong:

```text
reports/coverage_analysis.md
```

Các số đã ghi:

| Metric | Achieved | Target | Status |
|---|---:|---:|---|
| Functional covergroup bins | 56.77% | 100% | OPEN |
| Statements | 40.60% | 95% | OPEN |
| Branches | 25.92% | 90% | OPEN |
| Toggles | 51.78% | 85% | OPEN |
| FSM states | 69.23% | 100% | OPEN |
| FSM transitions | 38.18% | 95% | OPEN |
| Assertions hit | 91.03% | 100% | OPEN |

Các vùng chưa cover tốt:

- IRQ covergroup 0% trong run được ghi nhận.
- Trap/exception crosses phần lớn chưa cover.
- Byte-enable/alignment crosses còn thưa.
- ICache, PMP, debug và SecureIbex chưa reachable trong cấu hình `small`.
- FSM/branch thấp do mới dùng một họ ISA test và vài directed test ngắn.

## 7. Kiến Trúc UVM

Tài liệu kiến trúc nằm trong:

```text
docs/architecture.md
```

Hierarchy chính:

```text
ibex_base_test
└── ibex_env
    ├── imem_agent
    ├── dmem_agent
    ├── ctrl_agent
    ├── irq_agent
    ├── rvfi_agent
    ├── ibex_virtual_sequencer
    ├── ibex_spike_scoreboard
    └── ibex_coverage_collector
```

Package chính:

```text
tb/pkg/ibex_uvm_pkg.sv
```

Package này include:

```text
ibex_mem_agent.sv
ibex_ctrl_agent.sv
ibex_irq_agent.sv
ibex_rvfi_agent.sv
ibex_env.sv
ibex_tests.sv
```

## 8. Top Testbench

Top testbench:

```text
tb/top/ibex_tb_top.sv
```

Top này tự instantiate:

```text
ibex_top_tracing
ibex_mem_if
ibex_ctrl_if
ibex_irq_if
ibex_rvfi_if
```

Nó cũng tự map nhiều signal RVFI:

```text
dut.rvfi_valid
dut.rvfi_order
dut.rvfi_insn
dut.rvfi_trap
dut.rvfi_intr
dut.rvfi_mode
dut.rvfi_rd_addr
dut.rvfi_rd_wdata
dut.rvfi_pc_rdata
dut.rvfi_pc_wdata
...
```

Một số metadata LSU không có trên external data bus được lấy trực tiếp từ hierarchy
DUT:

```text
dut.u_ibex_top.u_ibex_core.load_store_unit_i.handle_misaligned_d
dut.u_ibex_top.u_ibex_core.load_store_unit_i.addr_incr_req_o
dut.u_ibex_top.u_ibex_core.priv_mode_lsu
```

Điểm này làm UVM phụ thuộc mạnh vào internal hierarchy của Ibex.

## 9. Memory Model Và Memory Agents

Memory agent nằm trong:

```text
tb/mem_agent/ibex_mem_agent.sv
```

Nó có:

- `ibex_sparse_mem`: associative sparse memory model.
- `ibex_mem_txn`: transaction cho imem/dmem.
- `ibex_mem_response_seq`: reactive response sequence.
- `ibex_mem_driver`: drive grant/rvalid/rdata/error.
- `ibex_mem_monitor`: monitor request/response và publish transaction.

Instruction memory và data memory dùng chung sparse memory:

```systemverilog
imem_cfg.mem = mem;
dmem_cfg.mem = mem;
```

Binary được load vào sparse memory tại `boot_addr`.

## 10. Control, IRQ, RVFI Agents

Các agent chính:

| Agent | File | Vai trò |
|---|---|---|
| Control agent | `tb/ctrl_agent/ibex_ctrl_agent.sv` | reset, fetch_enable, debug_req, scramble defaults |
| IRQ agent | `tb/irq_agent/ibex_irq_agent.sv` | random/directed IRQ pulses |
| RVFI agent | `tb/rvfi_agent/ibex_rvfi_agent.sv` | passive monitor retired instruction stream |

RVFI monitor có delay `#1ps` sau clocking block sample để dmem analysis hoàn tất trước
khi scoreboard step Spike trong cùng chu kỳ.

## 11. Scoreboard Và Spike Cosim

Scoreboard nằm trong:

```text
tb/env/ibex_env.sv
```

Class:

```systemverilog
ibex_spike_scoreboard extends uvm_scoreboard
```

Nó dùng DPI-C wrapper:

```text
tb/dpi/ibex_spike_dpi.cc
tb/dpi/ibex_spike_dpi.svh
```

Scoreboard làm ba việc chính:

1. Khi reset deassert, init Spike cosim.
2. Khi có completed dmem transaction, gọi `riscv_cosim_notify_dside_access`.
3. Khi có RVFI retired instruction, gọi `riscv_cosim_step`.

Nếu Spike mismatch:

```systemverilog
`uvm_fatal(get_full_name(), cosim_errors())
```

Done condition dựa vào data write tới signature area:

```text
signature_addr = 0x8fff_fffc
```

## 12. Coverage Collector

Coverage collector nằm trong:

```text
tb/env/ibex_env.sv
```

Class:

```systemverilog
ibex_coverage_collector
```

Covergroup chính:

| Covergroup | Nội dung |
|---|---|
| `rvfi_cg` | opcode, compressed, trap, interrupt, mode, rd, opcode x trap, compressed x trap |
| `mem_cg` | direction, byte enable, alignment, latency, error, direction x byte-enable |
| `irq_cg` | software/timer/external/fast/NMI IRQ |

Coverage collector này là functional coverage riêng của standalone UVM, không phải
`core_ibex_fcov_if` của Ibex DV gốc.

## 13. Assertions

Assertion file:

```text
tb/assertions/ibex_protocol_sva.sv
```

Theo `docs/vplan.md`, các property chính gồm:

- request stable until grant
- no response without pending request
- bounded response
- no unknown response
- RVFI order monotonic
- reset clears bus outputs

`reports/formal_assist.md` ghi rằng các property đã pass simulation, nhưng chưa có
formal proof vì workspace chưa cấu hình formal solver/flow.

## 14. Flow Chạy

Makefile chính:

```text
Makefile
```

Các target quan trọng:

| Target | Vai trò |
|---|---|
| `make smoke` | build firmware smoke rồi chạy UVM |
| `make run TEST=<uvm_test> BIN=<bin> SEED=<n>` | compile và chạy một UVM test với binary |
| `make random RVDV_TEST=<name> SEED=<n>` | generate RISC-V DV rồi chạy UVM |
| `make random-regression` | generate nhiều seed và chạy từng seed |
| `make coverage-report` | merge UCDB và xuất report |

Luồng tổng quát:

```text
firmware.S hoặc riscv-dv
  -> GCC/objcopy
  -> flat binary
  -> sparse memory + Spike memory
  -> ibex_tb_top / Ibex RTL
  -> RVFI + dmem monitor
  -> Spike cosim scoreboard
  -> PASS/FAIL + UCDB
```

## 15. RISC-V DV Integration

Script:

```text
scripts/gen_riscv_dv.py
scripts/riscv_dv_regression.py
```

`gen_riscv_dv.py` copy target từ Ibex gốc:

```text
dv/uvm/core_ibex/riscv_dv_extension
```

rồi render `riscv_core_setting.sv` theo config:

```text
ibex_config = configs["small"]
```

Sau đó gọi:

```text
vendor/google_riscv-dv/run.py
```

với ISA:

```text
rv32imc
```

và compile output thành `.bin` để đưa vào standalone UVM.

## 16. Cấu Hình DUT

Theo `docs/architecture.md`, target ban đầu là cấu hình Ibex `small`:

```text
RV32IMC
RegFileFF
không ICache
không PMP
không SecureIbex
```

`tb/top/ibex_tb_top.sv` có parameter cho nhiều cấu hình hơn, nhưng default đang là:

```text
ICache = 0
DbgTriggerEn = 0
SecureIbex = 0
PMPEnable = 0
MHPMCounterNum = 0
```

Do đó các coverage liên quan ICache/PMP/SecureIbex/debug trigger không thể đóng bằng
một run default.

## 17. Khác Biệt So Với Ibex DV Gốc

UVM này không reuse các class chính của Ibex DV gốc:

| Ibex DV gốc | Verify_RISC_Ibex |
|---|---|
| `core_ibex_test_pkg` | `ibex_uvm_pkg` |
| `core_ibex_base_test` | `ibex_base_test` |
| `core_ibex_env` | `ibex_env` |
| `ibex_mem_intf_response_agent` | `ibex_mem_agent` |
| `irq_agent` | `ibex_irq_agent` |
| `ibex_cosim_agent` | `ibex_spike_scoreboard` |
| `core_ibex_tb_top` | `ibex_tb_top` |

Nói cách khác, đây là một UVM độc lập cho Ibex, không phải extension của Ibex DV gốc.

## 18. Khác Biệt So Với `user_uvm_ext`

`user_uvm_ext` trong repo hiện tại là extension mỏng:

```systemverilog
user_core_ibex_base_test extends core_ibex_base_test
```

Nó giữ nguyên:

```text
core_ibex_env
Ibex memory agents
IRQ agent
Spike/cosim agent
scoreboard
core_ibex_tb_top
Ibex make/yaml flow
```

`Verify_RISC_Ibex-main` thì tự viết lại toàn bộ môi trường:

```text
top
interfaces
agents
env
scoreboard
coverage collector
Makefile flow
```

Vì vậy `Verify_RISC_Ibex-main` có thể hữu ích để học hoặc thử nghiệm một UVM độc lập,
nhưng nó không đáp ứng đúng yêu cầu "dựa theo UVM gốc của Ibex Core" nếu hiểu theo
nghĩa reuse official Ibex DV environment.

## 19. Điểm Mạnh

- Kiến trúc nhỏ, dễ đọc hơn Ibex DV gốc.
- Có RVFI passive agent và Spike lockstep scoreboard.
- Có sparse memory model rõ ràng.
- Có covergroup riêng cho RVFI, memory và IRQ.
- Có scripts RISC-V DV integration.
- Có reports mô tả coverage gap và sign-off status.

## 20. Rủi Ro / Giới Hạn

- Không dùng official Ibex DV env/agent/scoreboard.
- Phụ thuộc internal hierarchy của Ibex cho một số LSU metadata.
- Default target chỉ là `small` config, không cover PMP/ICache/SecureIbex.
- Testplan rộng hơn phần test class hiện implement.
- Một số feature trong vplan còn ở mức kế hoạch.
- Formal properties mới simulation-validated, chưa prove.
- Coverage target còn xa sign-off.
- Run path trong Makefile dùng default đường dẫn cũ như `../ibex_verify/ibex`, cần chỉnh
  nếu chạy trong repo hiện tại.

## 21. Kết Luận

Testplan của `Verify_RISC_Ibex-main` là `docs/vplan.md`, gồm 15 feature từ reset,
bus protocol, ISA, LSU, branch/jump, trap, IRQ, CSR, debug đến architectural
equivalence với Spike.

Hiện trạng UVM này đã chứng minh được smoke/waitstate/reset và một phần RISC-V DV
random arithmetic regression, nhưng chưa sign-off. Nó là một standalone UVM tự xây
dựng cho Ibex, khác bản chất với `user_uvm_ext`, vốn là extension mỏng dựa trên UVM
gốc của Ibex DV.
