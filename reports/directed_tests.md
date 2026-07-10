# Directed test report

Run date: 2026-06-23  
Simulator: Questa 2021.2_1, UVM 1.2  
DUT: lowRISC Ibex revision `022f0840`, `small` configuration

| Test | Seed | Result | Purpose | Scoreboard |
|---|---:|---|---|---:|
| `ibex_smoke_test` | 1 | PASS | Bootstrap, RV32I/M/C, load/store, test signature | 22/22 |
| `ibex_waitstate_test` | 2 | PASS | Random grant and response back-pressure | 20/20 |
| `ibex_reset_test` | 3 | PASS | Reset during execution and Spike re-initialization | 32/32 across reset |

All runs finished with zero UVM error/fatal, zero SVA error and zero Spike mismatch.
`ibex_irq_test` is implemented but is not counted as P0 pass until run with a generated
program that enables interrupts and supplies a handler.

