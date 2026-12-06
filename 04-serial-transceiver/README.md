# 04 – Moore-FSM Serial Transceiver

**Goal.** Design a minimal serial link (one start bit, 4 data bits, one stop bit) as two finite-state machines, with attention to signed-number handling in SystemVerilog.

**Task.** Pre-lab questions (signed ranges/comparison, `` `timescale``), state diagrams for TX and RX, a loop-back testbench, and a timing diagram.

**Implementation**
- `src/tx_fsm.sv` – transmitter: three-process Moore FSM (`IDLE → START → BIT0..BIT3 → STOP`), data latched when a transfer starts, line idles high, LSB first.
- `src/rx_fsm.sv` – receiver: FSM plus shift register. Because both FSMs share one clock, the RX state lags the wire by one cycle; the shift enable is aligned accordingly (documented in the source comments and the report).
- `tb/tb_transceiver.sv` – 50 MHz clock, TX wired to RX, sends six signed values (+3, −1, 0, −8, +7, −4) and compares what is received.
- `docs/report.pdf` – report (Persian) with state diagrams and timing diagram.

**Run**
```sh
mkdir -p sim
iverilog -g2012 -o sim/sim.out src/tx_fsm.sv src/rx_fsm.sv tb/tb_transceiver.sv && vvp sim/sim.out
```
Verified output: `SUMMARY: 6/6 PASS`. Icarus prints some "constant selects in always_*" notices for `tx_fsm.sv`; they do not affect the result. The testbench writes `sim/wave.vcd`, so the `sim/` folder must exist.
