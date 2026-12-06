# 02 – Up/Down Counter with 7-Segment Display

**Goal.** Build a counter + display system and use it to study common Verilog coding pitfalls.

**Task** (as organized in the report)
- A: implement the base design;
- B: introduce a bug by using blocking assignments in a clocked block and compare simulation/synthesis behaviour;
- C: compare a hand-written sensitivity list with `always @(*)`;
- D: examine the effect of statement order when mixing blocking and non-blocking assignments in one clocked block.

**Implementation**
- `src/basic.v` – `up_down_counter` (4-bit, async active-low reset, synchronous load with priority, enable, up/down), `seven_seg_decoder` (hex digit → segments a–g, combinational), and `top_module` connecting them.
- `src/variants/` – the experimental versions: `bug.v` (blocking assignments), `procedural.v` / `procedural_star.v` (`always @(Hex)` vs. `always @(*)`), `mixed_before.v` (non-blocking copy placed before the blocking computation: the counter advances every second cycle) and `mixed.v` (correct order).
- `tb/tb_counter_display.v` – testbench built on tasks that step the counter up/down and sample the display.
- `docs/` – report (`report.pdf`, Persian) and waveform screenshots for each experiment.

**Run**
```sh
iverilog -g2012 -o sim src/basic.v tb/tb_counter_display.v && vvp sim
```
Variants are used by swapping the file in the command above. The testbench writes `counter_display.vcd`.
