# Ibex UVM verification plan

## Mục tiêu coverage

| Metric | Target |
|---|---:|
| Functional/V-plan | 100% |
| Line | >= 95% |
| Branch | >= 90% |
| Toggle | >= 85% |
| FSM state | 100% |
| FSM transition | >= 95% |
| Assertion triggered | 100% |

## Feature matrix

| ID | Feature | Priority | Tests / stimulus | Assertions | Coverpoints |
|---|---|---|---|---|---|
| F001 | Reset vector và bootstrap | P0 | `ibex_smoke_test`, `ibex_reset_test` | reset outputs known; no response while reset | reset count, first PC |
| F002 | Instruction bus protocol | P0 | smoke + imem randomized waits | request stable to grant; no spurious response | grant/response latency |
| F003 | Data load/store, byte enable | P0 | `ibex_load_store_test` | request stable; response has pending request | read/write, byte-enable, alignment |
| F004 | RV32I arithmetic/logical | P0 | RISC-V DV `riscv_arithmetic_basic_test` | RVFI order monotonic | opcode x destination register |
| F005 | M extension | P0 | RISC-V DV machine/random tests | Spike lockstep | MUL/DIV opcode bins |
| F006 | C extension | P0 | RISC-V DV machine/random tests | aligned fetch protocol | compressed x branch/trap |
| F007 | Branch/jump control flow | P0 | RISC-V DV jump/loop tests | RVFI PC changes only on valid retire | branch direction, PC delta |
| F008 | Illegal/ECALL/EBREAK traps | P0 | directed binaries + RISC-V DV illegal/ebreak | trap must carry RVFI valid | trap x opcode |
| F009 | Interrupt entry/return | P0 | `ibex_irq_test` + generated handler | bounded IRQ-to-handler observation | IRQ type x privilege |
| F010 | CSR và privilege modes | P1 | RISC-V DV CSR/machine-mode tests | Spike lockstep | privilege x CSR opcode |
| F011 | Memory back-pressure | P0 | `ibex_waitstate_test` | request/control stable while not granted | min/max grant and response wait |
| F012 | Reset during active transfer | P0 | `ibex_reset_test` | pending state cleared by reset | reset x outstanding request |
| F013 | Debug request | P1 | `ibex_debug_test` + debug sections | bounded request-to-debug entry | debug request x RVFI mode |
| F014 | Constrained-random ISA stream | P0 | at least 10 RISC-V DV seeds | all protocol + Spike checks | all instruction/memory crosses |
| F015 | Architectural equivalence | P0 | every executable test with cosim enabled | no Spike mismatch | retired/trapped instruction counts |

## Directed-test entry criteria

- F001-F003 smoke test phải pass và không có `UVM_ERROR/UVM_FATAL` trước random.
- Error/trap/reset paths dùng test riêng, không dựa vào xác suất random.
- Mỗi directed run dùng seed cố định và binary được lưu cùng log.

## Random regression

- Smoke: P0 directed tests.
- Nightly: toàn bộ directed tests + 100 RISC-V DV seeds.
- Weekly: 1000 seeds.
- Sign-off: 10000 seeds, toàn bộ coverage target đạt hoặc có waiver được duyệt.

Mỗi random seed phải bật scoreboard. Một mismatch hoặc `UVM_FATAL` dừng seed ngay;
không merge coverage của run lỗi vào sign-off database.

## SVA list

- `p_req_stable_until_grant`: address/write/byte-enable/write-data không đổi khi request chờ grant.
- `p_no_response_without_request`: rvalid chỉ xuất hiện sau một request đã grant.
- `p_response_eventually`: request đã grant nhận response trong bound cấu hình cho formal/simulation.
- `p_no_unknown_response`: response data/error không chứa X khi rvalid.
- `p_rvfi_order_monotonic`: `rvfi_order` tăng đúng một cho mỗi RVFI valid instruction.
- `p_reset_clears_bus_outputs`: testbench grant/rvalid bị hạ khi reset.

