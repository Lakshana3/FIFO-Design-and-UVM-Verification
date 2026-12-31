# Expanded functional coverage regression — 31 December 2026

- Tested source commit: `4bc82acf581cf7a9d9ebf3b685f9731e3af32749`
- Branch: `verification/functional-coverage-closure`
- Simulator: Verilator 5.055 devel rev v5.054-720-gcc0cb5ce7 (mod)
- Accellera UVM 2020.3.1, commit `78c06547a2a0a29b3dc9dcafae62b75b2ff61544`
- Seeds: 42 and 20261231 (same executable)
- [GitHub Actions run 52920486127](https://github.com/Lakshana3/FIFO-Design-and-UVM-Verification/actions/runs/52920486127) — PASS
- Archived workflow artifact: [uvm-regression-log](https://github.com/Lakshana3/FIFO-Design-and-UVM-Verification/actions/runs/52920486127/artifacts/18311861279) (14-day retention; expires 14 January 2027).
- Artifact SHA256: `2f4afb825bbdbc89e3a0e64ac6d16788db15193b5bc210675f60fc50cf3e3c8e`

Both seeds passed 1,726 queue-scoreboard checks, hit all 36 operation × exact occupancy combinations, 256 accepted write bytes, 256 accepted read bytes, and all three pre-reset occupancy classes.

Both seeds reported 100.00% for the native functional covergroups and closed all explicit required bins, with zero UVM errors/fatals.

## Simulator transcript excerpts

### Seed 42

```text
UVM_INFO tb/fifo_pkg.sv(121) @ 17657000: uvm_test_top.env.sb [SUMMARY] checks=1726 errors=0 coverage=100.00%
UVM_INFO tb/fifo_pkg.sv(122) @ 17657000: uvm_test_top.env.sb [COVERAGE_CLOSURE] op_occupancy=36/36 accepted_write_bytes=256/256 accepted_read_bytes=256/256 reset_states=3/3 data_cg=100.00% reset_cg=100.00%
UVM_WARNING :    2
UVM_ERROR :    0
UVM_FATAL :    0
```

### Seed 20261231

```text
UVM_INFO tb/fifo_pkg.sv(121) @ 17657000: uvm_test_top.env.sb [SUMMARY] checks=1726 errors=0 coverage=100.00%
UVM_INFO tb/fifo_pkg.sv(122) @ 17657000: uvm_test_top.env.sb [COVERAGE_CLOSURE] op_occupancy=36/36 accepted_write_bytes=256/256 accepted_read_bytes=256/256 reset_states=3/3 data_cg=100.00% reset_cg=100.00%
UVM_WARNING :    2
UVM_ERROR :    0
UVM_FATAL :    0
```

Each seed reported two UVM-library warnings: NO_DPI_USED and NO_VISIT_CHECK (DPI/name checking disabled). They are not design verification errors.

The coverage percentages refer to the defined functional model; they do not establish exhaustive behavior, RTL code coverage, formal proof, or verification of configurations outside this UVM testbench. The original 19 December results are preserved.
