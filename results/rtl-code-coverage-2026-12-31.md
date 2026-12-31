# RTL code coverage — 31 December 2026

**Measured PASS** for both seeds 42 and 20261231 using the default WIDTH=8, DEPTH=8 instance.

- Tested code commit: `905fc375869b7a1a1f62fd2d87158bc9dd2a42a7`
- [CI run 52921899034](https://github.com/Lakshana3/FIFO-Design-and-UVM-Verification/actions/runs/52921899034)
- Simulator: Verilator 5.055 devel rev v5.054-720-gcc0cb5ce7 (mod); Accellera UVM 2020.3.1
- [Raw databases, per-point CSV, annotated RTL and logs](https://github.com/Lakshana3/FIFO-Design-and-UVM-Verification/actions/runs/52921899034/artifacts/18311549478) (14-day retention, expires 14 January 2027)
- Artifact digest: `sha256:0c4d565a5779db947b0d5e8de5fcec05731627afe6d6c1d74ae1910ff00d1e1b`
- Both seeds: 1,726 completed queue-scoreboard checks, 100.00% defined functional coverage, 0 UVM errors, 0 UVM fatals. Two UVM library configuration warnings per seed (NO_DPI_USED, NO_VISIT_CHECK).

## Actual simulator report

### Coverage summary

Verilator instrumented line/basic-block, branch outcome and directional toggle points.
Hit threshold: at least one event. All recorded RTL points remain in denominators.

| Database | Line/basic block | Branch | Toggle |
|---|---:|---:|---:|
| coverage-42.dat | 11/11 (100.00%) | 11/11 (100.00%) | 202/202 (100.00%) |
| coverage-20261231.dat | 11/11 (100.00%) | 11/11 (100.00%) | 202/202 (100.00%) |
| Merged | 11/11 (100.00%) | 11/11 (100.00%) | 202/202 (100.00%) |

| RTL source (merged) | Line/basic block | Branch | Toggle |
|---|---:|---:|---:|
| rtl/sync_fifo.sv | 11/11 (100.00%) | 11/11 (100.00%) | 202/202 (100.00%) |

## Unhit points (merged)

| File | Line | Column | Type | Comment | Hierarchy |
|---|---:|---:|---|---|---|
| None | | | | | |

No inferred statement/condition/MC/DC or code-coverage waiver is claimed.
Counts include reset/startup activity; parameters are those instantiated by the testbench.

Native Verilator summary independently confirms line 11/11, branch 11/11 and toggle 202/202. The existing directed coverage closure stimulus reached all code coverage points, so no additional stimulus was needed.

Scope: these are Verilator coverage points for the instantiated RTL, not a count of individual SystemVerilog statements, not condition/MC/DC coverage, and not exhaustive proof. Parameterized FIFO configurations remain a separate RTL regression. No RTL or earlier results were modified, and no points were waived or excluded within the measured RTL.
