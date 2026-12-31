# Synchronous FIFO design and UVM verification

M.E. VLSI Design second-semester UVM coursework (June 2024): designed a parameterized single-clock FIFO and verified data ordering, occupancy, full/empty flags, overflow/underflow and simultaneous read/write boundaries using a UVM queue scoreboard.

## Design
Parameterized single-clock FIFO (default width 8, depth 8); count-based flags and wraparound read/write pointers. Synchronous active-low reset. Registered read output and pulse status. Simultaneous read/write at full accepts both; at empty accepts write and flags underflow (no bypass). See the verification plan.

## Verification architecture
`fifo_sequence -> sequencer -> driver -> DUT/interface -> monitor -> queue scoreboard + coverage`

- Directed fill/drain, full replacement, empty simultaneous operations, overflow/underflow, wraparound, reset and 1,000 randomized operations.
- Scoreboard checks actual read data, accepted-operation behavior, occupancy and status each cycle against an independent queue.
- Functional coverage: all four operation combinations × each exact pre-operation occupancy level, all accepted write/read byte values, reset from empty/partial/full, overflow and underflow. Interface assertions check count/flag consistency.
- UVM testbench targets default configuration only; other widths/depths require parameterized interface and scoreboard.

## Run
From repository root:
```bash
python3 scripts/reference_test.py
export UVM_HOME=/path/to/uvm
bash scripts/run_questa.sh
```
The latter requires a SystemVerilog/UVM-capable Questa simulator/license and UVM sources, which are not bundled. Windows users can run the script in a Bash-compatible simulator environment or use equivalent vlog/vsim commands. Seed: SEED=42 by default.

## Status
Python reference model checks passed; see results/reference_test.txt.

**Verification rerun (19 December 2026):** RTL smoke regression passed; class-based UVM regression passed with Verilator 5.055 and Accellera UVM 2020.3.1 (seed 42): 1,034 scoreboard checks; 100.00% defined functional coverage, zero UVM errors and zero UVM fatals. See [verified UVM results and CI log](results/uvm-pass-2026-12-19.md) and [RTL smoke evidence](results/rtl-smoke-2026-12-19.md). Functional coverage is limited to the defined covergroups, not exhaustive proof or code coverage.


## Additional RTL corner regression (19 December 2026)
Additional RTL scoreboard regression passes 25,205 operations across width/depth configurations 1/1, 8/3, 13/5, 16/8 and 32/16, including non-power-of-two depths, boundary cases and reset. This is separate from the default-configuration UVM coverage.
[Actual passing GitHub Actions run](https://github.com/Lakshana3/FIFO-Design-and-UVM-Verification/actions/runs/50462770570). Tested commit `b25bc372a0807de940cef2ea5b516373f68795c7`. The prior class-based UVM design/testbench source is unchanged.

## Expanded UVM functional coverage (31 December 2026)
Both seeds passed 1,726 queue-scoreboard checks, hit all 36 operation × exact occupancy combinations, 256 accepted write bytes, 256 accepted read bytes, and all three pre-reset occupancy classes. Both seeds (42 and 20261231) passed with 100.00% defined functional coverage, all required explicit bins hit, zero UVM errors and zero UVM fatals. See the [verified coverage report](results/functional-coverage-2026-12-31.md), [coverage plan](docs/verification-plan.md) and [actual CI run](https://github.com/Lakshana3/FIFO-Design-and-UVM-Verification/actions/runs/52920486127). Coverage is scoped to the defined functional model; it is not RTL code coverage or exhaustive proof.

## RTL code coverage (31 December 2026)
Both seeds passed with **100.00% line/basic-block (11/11), branch (11/11), and directional toggle coverage (202/202)** for the default 8-bit, depth-8 instance. Each seed passed 1,726 scoreboard checks, with 100% defined functional coverage and zero UVM errors/fatals. See [measured report](results/rtl-code-coverage-2026-12-31.md) and [CI evidence](https://github.com/Lakshana3/FIFO-Design-and-UVM-Verification/actions/runs/52921899034). This is instrumented code-point coverage, not exhaustive proof or all parameter configurations.
