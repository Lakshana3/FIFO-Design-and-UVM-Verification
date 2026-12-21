# Synchronous FIFO design and UVM verification

Based on a previously completed M.E. coursework project (June 2024). The current educational implementation was developed after the coursework; original submission files are not available. The design contract below applies to the current implementation.

## Design
Parameterized single-clock FIFO (default width 8, depth 8); count-based flags and wraparound read/write pointers. Synchronous active-low reset. Registered read output and pulse status. Simultaneous read/write at full accepts both; at empty accepts write and flags underflow (no bypass). See the verification plan.

## Verification architecture
`fifo_sequence -> sequencer -> driver -> DUT/interface -> monitor -> queue scoreboard + coverage`

- Directed fill/drain, full replacement, empty simultaneous operations, overflow/underflow, wraparound, reset and 1,000 randomized operations.
- Scoreboard checks actual read data, accepted-operation behavior, occupancy and status each cycle against an independent queue.
- Functional coverage: read/write operation × pre-operation occupancy; overflow, underflow. Interface assertions check count/flag consistency.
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

**Verified on 19 December 2026:** RTL smoke regression passed; class-based UVM regression passed with Verilator 5.055 and Accellera UVM 2020.3.1 (seed 42): 1,034 scoreboard checks; 100.00% defined functional coverage, zero UVM errors and zero UVM fatals. See [verified UVM results and CI log](results/uvm-pass-2026-12-19.md) and [RTL smoke evidence](results/rtl-smoke-2026-12-19.md). Functional coverage is limited to the defined covergroups, not exhaustive proof or code coverage. The results apply to the current implementation, not the original coursework submission.


## Additional RTL corner regression (19 December 2026)
Additional RTL scoreboard regression passes 25,205 operations across width/depth configurations 1/1, 8/3, 13/5, 16/8 and 32/16, including non-power-of-two depths, boundary cases and reset. This is separate from the default-configuration UVM coverage.
[Actual passing GitHub Actions run](https://github.com/Lakshana3/FIFO-Design-and-UVM-Verification/actions/runs/50462770570). Tested commit `b25bc372a0807de940cef2ea5b516373f68795c7`. The prior class-based UVM design/testbench source is unchanged.
