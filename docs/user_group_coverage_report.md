# User Group Coverage Report

Report generated from the current merged coverage database:

```text
build/coverage/user_plan_merged.ucdb
```

Input reports:

```text
build/reports/user_plan/user_plan_coverage_summary.txt
build/reports/user_plan/user_plan_coverage_detail.txt
build/reports/user_plan/user_plan_run_summary.txt
```

## Overall Coverage

Merged input: 27 PASS-only UCDBs.

Regression input:

- 7 directed user testplan tests.
- 20 random RISC-V DV tests.
- Overall result: 27/27 PASS.

| Metric | Value |
|---|---:|
| Total coverage filtered view | 50.46% |
| Assertions | 93.15% |
| Covergroups | 75.70% |
| Covergroup bins | 1101 / 1739 = 63.31% |
| Branches | 31.67% |
| Conditions | 20.96% |
| Expressions | 17.26% |
| FSM states | 73.07% |
| FSM transitions | 40.00% |
| Statements | 44.38% |
| Toggles | 57.94% |

## Group Summary

| User testplan group | Covergroup | Coverage | Bins hit | Status |
|---|---|---:|---:|---|
| Single instruction - all supported ISA | `single_instr_cg` | 96.84% | 379 / 479 | Strong basic coverage |
| Exception / Illegal | `exception_illegal_cg` | 66.57% | 15 / 30 | Partial |
| Memory / LSU corner | `lsu_corner_cg` | 53.76% | 43 / 229 | Needs more directed cases |
| Branch / Jump corner | `branch_jump_cg` | 90.00% | 34 / 47 | Strong basic coverage |
| CSR / Privileged | `csr_priv_cg` | 86.11% | 22 / 30 | Good basic coverage |
| Interrupt / Debug | `interrupt_debug_cg` | 65.00% | 13 / 20 | IRQ partial, debug missing |
| Pipeline / Hazard | `pipeline_hazard_cg` | 93.12% | 26 / 37 | Strong basic coverage |

Feature-level coverage:

| Covergroup | Coverage | Bins hit | Main holes |
|---|---:|---:|---|
| `vplan_cg` | 86.66% | 13 / 15 | F012 reset during active transfer, F013 debug request |

## Per-Test Coverage Lines

The complete run list is in:

```text
build/reports/user_plan/user_plan_run_summary.txt
```

All 27 runs passed. The merged coverage report is generated from the PASS-only UCDB list:

```text
build/reports/user_plan/user_plan_merged_ucdb_list.txt
```

## 1. Single Instruction - All Supported ISA

Covergroup: `single_instr_cg`

Firmware/test:

```text
firmware/user_tests/single_instr_rv32i.S
ibex_single_instr_test
```

Coverage:

| Metric | Value |
|---|---:|
| Covergroup coverage | 96.84% |
| Bins hit | 379 / 479 |
| Raw bin hit rate | 79.12% |

Covered at basic level:

- Main instruction classes: R-type, I-type, load, store, branch, JAL/JALR, LUI/AUIPC, SYSTEM, compressed indicator.
- R/I `funct3` decode through retired RVFI instruction stream.
- x0/register-index coverage exists and is sampled.
- M-extension and C-extension coverpoints exist, but only bins hit by executed programs are counted.

Main holes:

| Hole | Current detail |
|---|---|
| x0 cross | `x0_corner` 71.59%; 100 / 352 cross bins still zero |
| Exact per-register closure | Random tests improved register spread, but sign-off still needs an explicit register-sweep program |

Next work:

- Add a directed register-sweep program that uses all `rd/rs1/rs2` indices.
- Add exact per-instruction directed blocks for all RV32I R/I opcodes.
- Add M-extension instruction directed cases if required for sign-off.

## 2. Exception / Illegal

Covergroup: `exception_illegal_cg`

Firmware/test:

```text
firmware/user_tests/exception_illegal.S
ibex_exception_illegal_test
```

Coverage:

| Metric | Value |
|---|---:|
| Covergroup coverage | 66.57% |
| Bins hit | 15 / 30 |
| Raw bin hit rate | 50.00% |

Covered at basic level:

- Trap seen.
- Illegal-like trap.
- ECALL/EBREAK/MRET/CSR-related system categories are partially exercised.
- Trap/system cross has partial coverage.

Main holes:

| Hole | Current detail |
|---|---|
| WFI | `system_seen.wfi` is zero |
| DRET | `system_seen.dret` is zero |
| Other system instruction | `system_seen.other_system` is zero |
| Trap PC delta variety | backward, forward non-sequential, same/other trap PC delta bins are zero |
| Trap x system cross | 35.71% |

Next work:

- Add WFI wakeup program with controlled IRQ.
- Add real debug/DRET flow only after debug ROM/resume path is implemented.
- Add more trap forms: CSR illegal, instruction access fault if supported, data-side error with handler.

## 3. Memory / LSU Corner

Covergroup: `lsu_corner_cg`

Firmware/test:

```text
firmware/user_tests/lsu_corner.S
ibex_lsu_corner_test
```

Coverage:

| Metric | Value |
|---|---:|
| Covergroup coverage | 53.76% |
| Bins hit | 43 / 229 |
| Raw bin hit rate | 18.77% |

Covered at basic level:

- Dmem load/store traffic.
- Byte/halfword/word access sizes at basic level.
- Byte-enable behavior partially.
- Memory latency observed in some buckets.

Main holes:

| Hole | Current detail |
|---|---|
| Byte enable combinations | `be` 50.00%; several BE patterns not hit |
| Address offset | `offset` 25.00%; offsets 1/2/3 bins are zero in monitor-level address field |
| Alignment | `aligned` 50.00%; unaligned bin not hit |
| Latency range | `latency` 40.00%; zero, one, long latency bins are zero |
| Error path | `error` 50.00%; error bin is zero |
| Cross coverage | `dmem_size_x_offset` 10.93%, `write_be_x_offset` 11.71% |

Next work:

- Add directed LSU sequence/program for exact byte-enable x offset combinations.
- Add misaligned halfword/word tests only when Spike/cosim expectation is clear.
- Add data memory delay/error injection with trap handler.

## 4. Branch / Jump Corner

Covergroup: `branch_jump_cg`

Firmware/test:

```text
firmware/user_tests/branch_jump_corner.S
ibex_branch_jump_test
```

Coverage:

| Metric | Value |
|---|---:|
| Covergroup coverage | 90.00% |
| Bins hit | 34 / 47 |
| Raw bin hit rate | 72.34% |

Covered at basic level:

- Branch types are exercised.
- JAL and JALR are observed.
- PC delta covers sequential, backward and forward paths.

Main holes:

| Hole | Current detail |
|---|---|
| Compressed not-taken path | `pc_delta.not_taken_seq16` is zero |
| Branch outcome cross | `branch_x_delta` 26.66%, many branch type x PC delta combinations missing |

Next work:

- Add compressed branch/jump cases.
- Add directed branch matrix: each branch type x taken/not-taken x forward/backward.
- Add JALR low-bit clearing and link-register variations if deeper closure is needed.

## 5. CSR / Privileged

Covergroup: `csr_priv_cg`

Firmware/test:

```text
firmware/user_tests/csr_privileged.S
ibex_csr_priv_test
```

Coverage:

| Metric | Value |
|---|---:|
| Covergroup coverage | 86.11% |
| Bins hit | 22 / 30 |
| Raw bin hit rate | 73.33% |

Covered at basic level:

- CSR read/write/set/clear instruction classes.
- CSR immediate/register operation distinction.
- Machine mode coverage.
- Trap/system interaction is partially covered.

Main holes:

| Hole | Current detail |
|---|---|
| WFI | `system_kind.wfi` is zero |
| DRET | `system_kind.dret` is zero |
| CSR x mode cross | 50.00%; non-machine mode combinations are not expected without extra privilege setup |

Next work:

- Add WFI + IRQ wake test.
- Add DRET only with real debug flow.
- Add trap handler signature that records `mcause/mepc/mtval` for direct coverage.

## 6. Interrupt / Debug

Covergroup: `interrupt_debug_cg`

Firmware/test:

```text
firmware/user_tests/interrupt_debug.S
ibex_interrupt_debug_test
```

Coverage:

| Metric | Value |
|---|---:|
| Covergroup coverage | 65.00% |
| Bins hit | 13 / 20 |
| Raw bin hit rate | 65.00% |

Covered at basic level:

- Software interrupt is exercised.
- Interrupt trap entry and MRET return are partially covered.
- IRQ monitor and RVFI/control sampling are connected.

Main holes:

| Hole | Current detail |
|---|---|
| Timer interrupt | high bin is zero |
| External interrupt | high bin is zero |
| Fast interrupt | high bin is zero |
| NMI | high bin is zero |
| Debug request pulse | high bin is zero |
| Debug entry | high bin is zero |
| DRET | high bin is zero |

Next work:

- Add timer/external/fast/NMI IRQ tests.
- Add WFI wakeup with IRQ.
- Add real debug ROM/resume flow before attempting debug entry/DRET coverage.

## 7. Pipeline / Hazard

Covergroup: `pipeline_hazard_cg`

Firmware/test:

```text
firmware/user_tests/pipeline_hazard.S
ibex_pipeline_hazard_test
```

Coverage:

| Metric | Value |
|---|---:|
| Covergroup coverage | 93.12% |
| Bins hit | 26 / 37 |
| Raw bin hit rate | 70.27% |

Covered at basic level:

- Back-to-back ALU dependency.
- Load-use dependency.
- Store-after-ALU dependency.
- Branch-after-ALU dependency.
- Back-to-back branch/jump and load/store patterns.
- PC delta categories.

Main holes:

| Hole | Current detail |
|---|---|
| Dependency x PC delta cross | 45.00%, 11 / 20 cross bins missing |

Next work:

- Add branch-after-load and branch-after-store variants.
- Add load-use with memory delay.
- Add dependency patterns combined with forward/backward branch PC deltas.

## Interpretation

The current regression is good for a basic directed user testplan smoke. It proves that the standalone UVM, Spike scoreboard, assertions and functional coverage collector are working after the refactor.

It is not a full coverage closure. The lowest areas are LSU cross coverage, register index spread, debug/DRET, WFI wakeup, reset during active transfer and memory error paths.
