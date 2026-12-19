# UVM regression attempt — 19 Dec 2026

- Source commit: a2e5b2385eb073b8bb7506da224b490b8c5e2474
- [GitHub Actions log](https://github.com/Lakshana3/FIFO-Design-and-UVM-Verification/actions/runs/50421426939)
- Simulator: Verilator 5.032 with current public Accellera UVM source.
- Outcome: compile failed; class-based simulation did not run.
- Observed errors include a library package/class `type_id` resolution error and unsupported covergroup, coverpoint, bin and cross constructs.

The independently run RTL smoke test passed. This experimental toolchain does not establish UVM correctness or functional coverage. Retain the original covergroups; next step is a compatible UVM simulator (e.g. Questa, VCS or Xcelium), using the existing run scripts and reviewing zero error/fatal counts and measured coverage.
