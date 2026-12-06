# ASIC/FPGA System Design (25-776)

| | |
|---|---|
| **University** | Sharif University of Technology |
| **Department** | Electrical Engineering |
| **Course no.** | 25-776 |
| **Semester** | Spring 2025–2026 |
| **Instructor** | Farshad Baharvand |
| **Student** | Mahan Majlesi (402170516) |

## About the course

The course covers digital design in Verilog/SystemVerilog for FPGA and ASIC flows: structural vs. RTL modelling, synthesizable coding style, parameterized design with `generate`, finite-state machines, timing analysis, and a final design project. The work below consists of five homework assignments and one project; the homework designs were simulated with Icarus Verilog.

## Projects

| # | Folder | Goal |
|---|---|---|
| 1 | [`01-register-file`](01-register-file) | A 4×4-bit register file on a bidirectional bus, built once structurally and once at RTL level, and compared. |
| 2 | [`02-counter-seven-seg`](02-counter-seven-seg) | A 4-bit up/down counter driving a 7-segment decoder, plus experiments on blocking/non-blocking assignments and sensitivity lists. |
| 3 | [`03-lfsr`](03-lfsr) | A parameterized LFSR (`generate for`), width selection via `generate if`/`case`, and a self-checking testbench. |
| 4 | [`04-serial-transceiver`](04-serial-transceiver) | Moore-FSM serial transmitter and receiver for signed 4-bit data, with a loop-back testbench. |
| 5 | [`05-timing-analysis`](05-timing-analysis) | Setup/hold and clock-skew analysis of a small shift-register circuit, using hand calculation and simulation sweeps. |
| 6 | [`06-dual-ro-temp-engine`](06-dual-ro-temp-engine) | Digital measurement engine that compares a temperature-dependent ring-oscillator clock against a fixed clock. |

Each project folder has its own README with a summary, structure, and run instructions. A longer write-up of how the semester progressed is in [`report/main.pdf`](report/main.pdf) (LaTeX source in `report/`).

## Tools and technologies

- Verilog-2001 and SystemVerilog (`-g2012`)
- [Icarus Verilog](https://steveicarus.github.io/iverilog/) (`iverilog` / `vvp`) for simulation
- Shell scripting for parameter sweeps (project 5)
- LaTeX (XeLaTeX) for the reports, which are written in Persian
- Project 6 testbenches are prepared for post-synthesis simulation with a TSMC 180 nm cell library (library and netlist not included)

## Note

This repository contains only my own work: source code, testbenches, scripts, and my reports. Course materials (slides, handouts, assignment sheets, and instructor-provided code) are not included.
