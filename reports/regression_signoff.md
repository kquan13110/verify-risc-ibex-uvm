# Regression and sign-off report

## Results

- SystemVerilog compile: 0 errors, 0 unsuppressed warnings.
- Directed tests: 3/3 PASS.
- RISC-V DV integration seed 7: PASS, 10,100 scoreboard checks.
- Constrained-random regression seeds 100-109: 10/10 PASS.
- Ten-seed scoreboard total: 100,968 checks, 0 mismatches.
- All completed simulations: 0 UVM error/fatal and 0 SVA error.
- Spike DPI and UCDB generation: PASS.

Seed-level results are recorded in
`build/reports/riscv_arithmetic_basic_test_seed_log.csv`.

## Sign-off decision

**NOT SIGNED OFF.** The standalone environment and RISC-V DV/Spike data path are
validated, but coverage targets are not closed and formal P0 properties are not proven.
No RTL bug was observed in the executed scope.

## Open items

- Execute the remaining V-plan ISA, trap, IRQ, debug, PMP and configuration tests.
- Reach coverage targets or obtain reviewed waivers.
- Run formal assist and prove P0 protocol/order properties.
- Run nightly/weekly seed tiers before design sign-off.

