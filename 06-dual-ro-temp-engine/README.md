# 06 – Dual Ring-Oscillator Temperature Measurement Engine

**Goal.** Digital block of a temperature sensor: it measures a temperature-dependent ring-oscillator (RO) clock against a fixed main clock and outputs the frequency ratio as a fixed-point number.

**What the design does** (read from the source; the project specification was not in the folder)
- `src/dual_ro_temp_engine.sv` – top level with a Moore FSM `IDLE → SETTLE → GATE → COMPUTE → RESULT`. On `meas_en` it enables the temperature RO, waits `settle_cycles` main-clock cycles, then opens a gate of `gate_width` cycles, then starts the divider and registers the result into `ratio_out` (Q4.16, 20 bits) with `valid`/`busy` flags.
- `src/counter.v` – main-clock gate/settle counter with `done` flag.
- `src/cdc_2ff_sync.v` – two-flop synchronizer moving the gate-active signal into the RO clock domain.
- `src/temp_counter.v` – counts RO clock cycles while the synchronized gate is active.
- `src/divider_shifter.sv` – replaces division with a left shift (`temp_cnt << (FRAC_BITS − log2(GATE_VAL))`), which assumes a power-of-two gate width.
- `src/debug_defines.svh` – `` `define DEBUG`` switch for optional `$display` tracing.
- `tb/` – four testbenches: a frequency-sweep/golden-model testbench (`tb_extended.sv`), a general-parameter variant (`tb_extended_general.sv`), a three-frequency test (`tb_dual_ro_temp_engine.sv`: 500, 200 and 50 kHz; a comment notes the intended temperature calibration), and an early outline (`tb_dual_ro_temp_engine.v`). They check `busy`/`valid` behaviour and the ratio against a golden model. The main clock is 131.072 kHz.

**Tools.** SystemVerilog; the `.sv` testbenches are written for post-synthesis simulation (TSMC 180 nm library + synthesized netlist), which are not part of this repository.

**Run status (verified).** The design sources elaborate with Icarus Verilog:
```sh
iverilog -g2012 -s dual_ro_temp_engine -I src -o sim src/*.v src/*.sv
```
The testbenches were **not** run: the `.sv` ones need `defines.svh`, the technology library and the synthesized netlist, and `tb_dual_ro_temp_engine.v` is an unfinished outline that does not compile.
