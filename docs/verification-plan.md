# Verification plan

| ID | Stimulus | Expected check |
|---|---|---|
| F01 | Reset | Occupancy 0; empty true; event outputs clear |
| F02 | Fill to eight | All pushes accepted in order; full after eighth |
| F03 | Ninth write | Overflow pulse; occupancy unchanged |
| F04 | Drain | Ordered data, rd_valid on each accepted read |
| F05 | Read empty | Underflow pulse, no valid data |
| F06 | Simultaneous read/write at full | Oldest returned, replacement accepted, count stays eight |
| F07 | Simultaneous read/write at empty | Underflow, write accepted, count one |
| F08 | Continuous traffic | Pointer wrap, correct ordering |
| F09 | Random traffic | Queue scoreboard checks every accepted operation |
| F10 | Reset after traffic | Clear state; read empty flags underflow |

Baseline coverage targets: all 12 operation x grouped occupancy combinations; overflow/underflow observed. Baseline simulation coverage recorded in results/uvm-pass-2026-12-19.md. Remaining UVM extensions include parameterized depth/width and internal pointer assertions; the separate parameterized RTL regression remains in the repository.

## Expanded functional coverage closure (31 December 2026)

The original 19 December run remains archived and unchanged. New coverage is for
the default 8-bit, depth-8 synchronous FIFO:

| Requirement | Required unique bins | Directed stimulus |
|---|---:|---|
| Request combination (idle/read/write/both) x exact pre-operation occupancy 0–8 | 36 | Reset, fill to target level, apply each combination |
| Accepted write byte | 256 | All values 0–255 |
| Accepted read byte, matching queue | 256 | Read each written value |
| Pre-reset occupancy class (empty/partial/full) | 3 | Reset while at each class |

Native covergroups mirror these targets and also cover the overflow/underflow
flags. Scoreboard-validated monitor observations set explicit bitmaps; coverage
is not collected from sequence generation. The exact occupancy cross exercises
simultaneous read/write at empty, middle and full as well as blocked reads and
writes; correctness is checked against the queue model.

The regression reports per-group hits, lists missing bins, and fails on any
coverage hole or scoreboard error. CI runs seeds 42 and 20261231 using one
build and retains separate logs/coverage databases if generated. This is not
parameter-wide UVM coverage, internal pointer/RTL code coverage or formal proof.
The separate parameterized RTL regression remains unchanged. Expanded results
must come from actual simulation.

**Measured result:** both seeds achieved closure. See the [31 December regression evidence](../results/functional-coverage-2026-12-31.md).

## RTL code coverage
The modern Verilator UVM workflow enables line, branch and toggle instrumentation while retaining the functional covergroups and scoreboard gates. The reporting script requires nonempty databases, checks point identities and merged counts against both seeds, and counts only actual design files under `rtl/` (minimum one hit). All instrumented points remain in denominators. It emits per-seed and merged reports, point CSV and annotated RTL. See [measured results](../results/rtl-code-coverage-2026-12-31.md). No additional stimulus was necessary for this default instance.
