# 05 – Static Timing Analysis of a Shift Register

**Goal.** Understand flip-flop and gate timing parameters (clock-to-Q, propagation delay, setup, hold), find the critical path and maximum clock frequency, and study the effect of clock skew.

**Task.** The RTL (flip-flop, gates, clock generator with a `SKEW` parameter, 4-bit shift register) was provided by the instructor. My part: write a testbench, calculate the critical path by hand, sweep the clock period in simulation, run positive/negative skew cases, and report/fix any problems.

**Implementation**
- `tb/tb_timing_analysis.v` – testbench with `PERIOD` and `SKEW` overridable from the command line (`-P`); logs the register output at each clock edge.
- `scripts/run_sweep.sh` – sweeps the clock period for a given skew and compares the output sequence against a reference run, to find the functional failure boundary.
- `results/` – sweep results for skew 0, +0.3 ns and −0.5 ns, and notes on the negative-skew run.
- `docs/report.pdf` – report (Persian).

**Main findings (from the report)**
- Hand calculation gives a minimum period of 1.9 ns (≈526 MHz) for the critical paths.
- Icarus Verilog does not evaluate `$setup`/`$hold` checks, so the sweep detects only functional failure, which appeared at 1.4 ns (the 0.5 ns difference equals the setup time).
- Positive skew (+0.3 ns) gave no frequency benefit on the critical path.
- Negative skew (−0.5 ns) failed completely in simulation, differently from the small hold violation the formula predicts. The report traces it to how the provided clock generator models negative delay. The fix applied was restoring `SKEW = 0`.

**Not included / how to run.** The four provided RTL files are instructor material and are not in this repository, so the testbench and script cannot be run from this repo alone. `run_sweep.sh` expects the original layout (`rtl/`, `tb/`, `sim/` side by side) and `iverilog`/`vvp` on the path. With the provided files in `rtl/`, it was verified to simulate the testbench in a flat compile.
