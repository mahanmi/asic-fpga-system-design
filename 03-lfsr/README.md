# 03 – Parameterized LFSR

**Goal.** Practise `generate` constructs by building a configurable linear-feedback shift register, and verify it automatically.

**Task.** (A) a parameterized LFSR whose feedback is built with `generate for`; (B) a top level selecting 4/8/16-bit configurations with `generate if` (and `generate case` as a bonus); (C) a testbench that checks the output against a golden sequence using tasks; (D) a written comparison of the constructs and their synthesis implications.

**Implementation**
- `src/LFSR.v` – module `lfsr #(WIDTH, TAPS)`: feedback is the XOR-reduction of the tapped state bits (masked in a `generate for` loop); right-shifting register with async reset, load, and enable. A zero load value is replaced by all-ones to avoid the lock-up state; an `is_valid_state` function is included.
- `src/lfsr_top_if.v` – `lfsr_top` choosing 4-, 8- or 16-bit LFSR via `LFSR_TYPE` with `generate if`.
- `src/lfsr_top_case.v` – same selection with `generate case` (`lfsr_top_case`).
- `tb/lfsr_tb.v` – tests the 8-bit configuration against a 21-entry golden sequence (seed `10101010`) and reports an error count.
- `docs/report.pdf` – report (Persian).

**Run**
```sh
iverilog -g2012 -o sim src/LFSR.v src/lfsr_top_if.v tb/lfsr_tb.v && vvp sim
```
Verified output: `Test complete: 0 error(s)` / `ALL TESTS PASSED`.
