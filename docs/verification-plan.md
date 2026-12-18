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

Coverage targets: all 12 operation x occupancy combinations; overflow/underflow observed. Actual simulation coverage pending. Extend with depth 1 and non-power-of-two depth, width sweep, assertions for pointer bounds, and reset mid-stream after compile/run.
