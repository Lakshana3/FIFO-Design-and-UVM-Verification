# Synchronous FIFO design and UVM verification

Reconstruction of a previously completed M.E. coursework project (June 2024). The original files were lost. This is newly written source, not a recovered submission; design choices below are reconstruction assumptions.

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
Python reference model tested; see results/reference_test.txt. RTL compilation, UVM simulation, assertion outcomes and measured functional coverage are **pending**; no simulated pass or waveform is claimed. Review and execute the plan before sharing publicly.
