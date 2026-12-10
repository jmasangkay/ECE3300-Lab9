# ECE 3300 - Lab 9: Vending Machine

## Objective

The purpose of this lab is to design and implement a vending machine controller using a Finite State Machine (FSM) in Verilog on the Nexys A7-100T FPGA.

The vending machine accepts nickels, dimes, and quarters. Each item costs 25 cents. Once enough money is inserted, the machine dispenses the item and returns the appropriate change. After the item is taken, the machine resets and accepts coins for another transaction.

## Software and Hardware

- Vivado 2022.2
- Verilog HDL
- Nexys A7-100T FPGA
- GitHub

## Design Modules

| Module | Description |
|---|---|
| vending_machine.v | Controls the FSM, coin accumulation, dispensing, and change calculation. |
| button_pulse.v | Debounces the push buttons and generates a single pulse per press. |
| vending_display.v | Displays the total amount inserted and change due. |
| vending_top.v | Connects all modules to the FPGA inputs and outputs. |

## FPGA Button Controls

| Button | Function |
|---|---|
| BTNL | Insert nickel (5 cents) |
| BTNU | Insert dime (10 cents) |
| BTNR | Insert quarter (25 cents) |
| BTNC | Take item |
| BTND | Reset vending machine |

## LED Outputs

| LED | Function |
|---|---|
| LED0 | Return 5 cents |
| LED1 | Return 10 cents |
| LED2 | Return 20 cents |
| LED3 | Item dispensed |

For 15 cents of change, LED0 and LED1 are activated together.

## Seven-Segment Display

The four rightmost digits display the total amount inserted and the change due.

The first two digits represent the total amount inserted, while the last two digits represent the change.

| Total Inserted | Change | Display |
|---|---|---|
| 0 cents | 0 cents | 0000 |
| 5 cents | 0 cents | 0500 |
| 10 cents | 0 cents | 1000 |
| 25 cents | 0 cents | 2500 |
| 30 cents | 5 cents | 3005 |
| 35 cents | 10 cents | 3510 |
| 40 cents | 15 cents | 4015 |
| 45 cents | 20 cents | 4520 |

## FSM State Diagram

The FSM contains ten states representing the total amount inserted. Once the amount reaches or exceeds 25 cents, the machine dispenses the item and waits for the item_taken signal.

![FSM State Diagram](Diagrams/lab9_state_diagram.png)

## Block Diagram

The block diagram shows how the button pulse generators, vending machine controller, seven-segment display, and FPGA outputs are connected.

![Block Diagram](Diagrams/lab9_block_diagram.png)


## Simulation Results

Self-checking testbenches were used to verify each module and the complete vending machine design.

### 1. Vending Machine FSM Testbench

File: `vending_machine_tb.v`

Verifies coin accumulation, item dispensing, change calculation, and item collection.

![FSM Simulation 1](Screenshots/Simulation_Lab%209/Screenshot%202026-12-09%20153322.png)

![FSM Simulation 2](Screenshots/Simulation_Lab%209/Screenshot%202026-12-09%20153334.png)

### 2. Button Pulse Testbench

File: `button_pulse_tb.v`

Verifies button debouncing and single-pulse generation for each button press.

![Button Simulation 1](Screenshots/Simulation_Lab%209/Screenshot%202026-12-09%20153731.png)

![Button Simulation 2](Screenshots/Simulation_Lab%209/Screenshot%202026-12-09%20153743.png)

### 3. Seven-Segment Display Testbench

File: `vending_display_tb.v`

Verifies decimal conversion, display multiplexing, and seven-segment output patterns.

![Display Simulation 1](Screenshots/Simulation_Lab%209/Screenshot%202026-12-09%20154101.png)

![Display Simulation 2](Screenshots/Simulation_Lab%209/Screenshot%202026-12-09%20154112.png)

### 4. Integration Testbench

File: `vending_top_tb.v`

Verifies the integrated button inputs, vending machine FSM, change calculation, and LED outputs.

![Integration Simulation 1](Screenshots/Simulation_Lab%209/Screenshot%202026-12-09%20154851.png)

![Integration Simulation 2](Screenshots/Simulation_Lab%209/Screenshot%202026-12-09%20154903.png)


## FPGA Demonstration

The following video demonstrates the vending machine implemented on the Nexys A7-100T FPGA.

[Watch Lab 9 FPGA Demonstration](https://drive.google.com/file/d/1K6d1KsV0jq1sNX8FowiTjGmj2YLknL1r/view?usp=drivesdk)

## Conclusion

This lab demonstrated how a Finite State Machine can be used to control a vending machine. The design combines sequential logic, combinational logic, button debouncing, and seven-segment display multiplexing. Each module was tested individually before being integrated into the complete FPGA design. Through this lab, I gained a better understanding of FSMs and how multiple Verilog modules work together to implement a practical digital system.
