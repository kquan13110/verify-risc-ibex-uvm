# Coverage analysis

Merged database: `build/coverage/merged.ucdb`  
Inputs: directed smoke/wait-state/reset, RISC-V DV seed 7, and ten-seed regression
100-109. Full zero-bin detail is in `build/reports/coverage_uncovered.txt`.

| Metric | Achieved | Target | Status |
|---|---:|---:|---|
| Functional covergroup bins | 56.77% | 100% | OPEN |
| Statements | 40.60% | 95% line proxy | OPEN |
| Branches | 25.92% | 90% | OPEN |
| Toggles | 51.78% | 85% | OPEN |
| FSM states | 69.23% | 100% | OPEN |
| FSM transitions | 38.18% | 95% | OPEN |
| Assertions hit | 91.03% | 100% | OPEN |

## Main uncovered areas

- IRQ covergroup is 0% because the arithmetic program does not enable interrupt handling.
- Trap/exception crosses are largely uncovered; illegal instruction, ECALL, EBREAK and
  memory-error programs are still required.
- Data byte-enable/alignment crosses are sparse because arithmetic-basic intentionally
  disables load/store and branches; only directed smoke contributes data accesses.
- ICache, PMP, debug and SecureIbex logic are unreachable under the selected `small`
  configuration. They require separate configuration regressions, not waivers in this run.
- Low FSM/branch totals are expected from one ISA test family and three short directed tests.

## Closure plan

1. Add RISC-V DV machine-mode, random-instruction, jump/loop and illegal-instruction suites.
2. Add directed byte/halfword/misaligned load-store and bus-error binaries.
3. Run IRQ/debug binaries with matching UVM sequences.
4. Run separate PMP and OpenTitan configuration matrices.
5. Merge results, then classify structurally unreachable bins per configuration before any waiver.

