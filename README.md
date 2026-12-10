
# ECE 3300 - Lab 10: Morse Decoder

## Overview

The purpose of this lab is to design and implement a Morse code decoder using Verilog and the Nexys A7-100T FPGA board. The decoder identifies dots, dashes, letter gaps, and word gaps based on the duration of an input signal.

## Part 1 - Morse Decoder

The Morse decoder uses a timer and counter to measure how long the input signal is pressed or released. Each unit of time represents 50 ms.

### Output Signals

| Signal | Description |
|---|---|
| dot | Detects a short press |
| dash | Detects a long press |
| lg | Detects a letter gap |
| wg | Detects a word gap |

### Block Diagram

![Morse Decoder Block Diagram](Diagrams/lab10-block-diagram.png)

### Simulation Results

**Testbench: morse_decoder_tb.v**

The testbench verifies dot detection, dash detection, letter gaps, word gaps, and invalid button presses.

![Part 1 Simulation 1](Simulation/Simulation_Lab%2010/Screenshot%202026-12-09%20165029.png)

![Part 1 Simulation 2](Simulation/Simulation_Lab%2010/Screenshot%202026-12-09%20165041.png)

Part 1 does not require FPGA implementation.

---

## Part 2 - Morse Decoder Application

The Morse decoder is connected to a 5-bit shift register and a 3-bit counter. An XOR gate generates an enable signal whenever a dot or dash is detected.

- A dot is stored as 0.
- A dash is stored as 1.
- The shift register stores the five most recent Morse code symbols.
- The counter tracks how many symbols have been entered.
- The counter automatically resets after reaching five symbols.

### Block Diagram

![Morse Decoder Application Diagram](Diagrams/lab10%20-%20decoder-application-diagram.png)

### Simulation Results

**Testbench: morse_decoder_app_tb.v**

The testbench verifies the shift register, symbol counter, automatic counter reset, and manual reset functionality.

![Part 2 Simulation 1](Simulation/Simulation_Lab%2010/Screenshot%202026-12-09%20165407.png)

![Part 2 Simulation 2](Simulation/Simulation_Lab%2010/Screenshot%202026-12-09%20165417.png)

---

## FPGA Implementation

Part 2 was implemented on the Nexys A7-100T FPGA board. The center push button is used to enter Morse code symbols, while the down push button resets the system.

### Board Controls

| Component | Function |
|---|---|
| BTNC | Enter dots and dashes |
| BTND | Reset the system |
| AN0-AN4 | Display the 5-bit shift register |
| AN5-AN6 | Unused |
| AN7 | Display the symbol counter |
| DP | Disabled |

### Button Timing

| Action | Result |
|---|---|
| Quickly tap BTNC | Dot (0) |
| Hold BTNC for approximately 150-250 ms | Dash (1) |
| Press BTND | Reset |

### FPGA Testing

| Input | Counter | Shift Register |
|---|---|---|
| Reset | 0 | 00000 |
| Dot | 1 | 00000 |
| Dash | 2 | 00001 |
| Dash | 3 | 00011 |
| Dot | 4 | 00110 |
| Dash | 0 | 01101 |

The counter automatically resets to zero after the fifth symbol while the shift register retains its contents.

### FPGA Demonstration Video

[Watch Lab 10 - Morse Decoder FPGA Demonstration](https://drive.google.com/file/d/1h73cTo2r2B8sbivu9WkVPW1CXURLJVPy/view?usp=drivesdk)

---

## Verilog Files

| File | Description |
|---|---|
| morse_decoder.v | Morse code timing and detection logic |
| morse_decoder_tb.v | Part 1 self-checking testbench |
| morse_decoder_app.v | Shift register and counter implementation |
| morse_decoder_app_tb.v | Part 2 self-checking testbench |
| morse_decoder_top.v | FPGA top module and seven-segment display |
| XDC Constraints | FPGA pin assignments |

## Tools Used

- Vivado 2022.2
- Verilog HDL
- Nexys A7-100T FPGA
- Vivado Behavioral Simulation
- GitHub

## Conclusion

The Morse decoder was successfully designed, simulated, and implemented on the FPGA board. The system detects dots and dashes, stores the symbols in a shift register, and displays the number of entered symbols on the seven-segment display. This lab demonstrates the use of timers, counters, shift registers, XOR gates, and seven-segment displays in digital system design.
