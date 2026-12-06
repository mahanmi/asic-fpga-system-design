# 01 – Register File

**Goal.** Design a small register file (4 words × 4 bits) with a shared bidirectional data bus, in two styles, and compare them.

**Task.** Implement the design (a) structurally from sub-modules and (b) behaviourally at RTL level, write one testbench that can exercise either version, and discuss the differences (code length, simulation, `X`/`Z` handling).

**Implementation**
- `src/structural.v` – `top_module` built from `decoder_2_to_4`, four `reg_4bit` (async active-low reset via `rst_n`), a `mux4_4bit` read mux, and a `tri_buf_4bit` that drives the bus only during reads.
- `src/RTL.v` – `register_file_rtl`: one memory array, one clocked `always` block for write/reset, and one `assign` for the tri-state read path. Unknown addresses produce `X` on the bus.
- `tb/tb_register_file.v` – shared testbench; defining `USE_RTL` selects the RTL version, otherwise the structural one is tested.
- `docs/` – report (`report.pdf`, Persian) and the two simulation waveform screenshots.

**Run** (Icarus Verilog)
```sh
iverilog -g2012 -o sim src/structural.v tb/tb_register_file.v && vvp sim
iverilog -g2012 -DUSE_RTL -o sim src/RTL.v tb/tb_register_file.v && vvp sim
```
Both commands compile and run to completion; the testbench prints a trace and `SIMULATION COMPLETE` (no automatic pass/fail verdict). It writes `register_file.vcd` to the working directory.
