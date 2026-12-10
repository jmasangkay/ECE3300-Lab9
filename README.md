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
| 15 cents | 0 cents | 1500 |
| 20 cents | 0 cents | 2000 |
| 25 cents | 0 cents | 2500 |
| 30 cents | 5 cents | 3005 |
| 35 cents | 10 cents | 3510 |
| 40 cents | 15 cents | 4015 |
| 45 cents | 20 cents | 4520 |

## FSM State Diagram

The vending machine uses a Moore FSM containing ten states. Each state represents the total amount of money inserted. Once the amount reaches or exceeds 25 cents, the machine activates the dispense signal and determines the amount of change due.

The machine remains in its current dispensing state until the item_taken signal is activated.

![FSM State Diagram](Diagrams/lab9_state_diagram.png)

## Block Diagram

The block diagram shows how the button pulse generators, vending machine controller, seven-segment display controller, and FPGA inputs and outputs are connected through the top module.

![Block Diagram](Diagrams/lab9_block_diagram.png)

## Simulation Results

Self-checking testbenches were created to verify the functionality of each individual module and the complete vending machine design.

### 1. Vending Machine FSM Testbench

**File:** `vending_machine_tb.v`

This testbench verifies:

- Coin accumulation
- Exact payment
- Item dispensing
- Change calculation
- Ignoring additional coins while dispensing
- Resetting after the item is taken

![FSM Simulation 1](Screenshots/Simulation_Lab%209/Screenshot%202026-12-09%20153322.png)

![FSM Simulation 2](Screenshots/Simulation_Lab%209/Screenshot%202026-12-09%20153334.png)

### 2. Button Pulse Testbench

**File:** `button_pulse_tb.v`

This testbench verifies:

- Button debouncing
- Single-pulse generation
- Holding down a button
- Releasing and pressing a button again
- Ignoring unwanted button bouncing

![Button Pulse Simulation 1](Screenshots/Simulation_Lab%209/Screenshot%202026-12-09%20153731.png)

![Button Pulse Simulation 2](Screenshots/Simulation_Lab%209/Screenshot%202026-12-09%20153743.png)

### 3. Seven-Segment Display Testbench

**File:** `vending_display_tb.v`

This testbench verifies:

- Binary-to-decimal conversion
- Correct seven-segment output patterns
- Active-low anode selection
- Display multiplexing
- Displaying the total inserted and change due

![Display Simulation 1](Screenshots/Simulation_Lab%209/Screenshot%202026-12-09%20154101.png)

![Display Simulation 2](Screenshots/Simulation_Lab%209/Screenshot%202026-12-09%20154112.png)

### 4. Integration Testbench

**File:** `vending_top_tb.v`

This testbench verifies:

- Integration of the button pulse generators and FSM
- Coin insertion using simulated button presses
- Correct change calculation
- Correct LED outputs
- Item collection
- Reset functionality

![Integration Simulation 1](Screenshots/Simulation_Lab%209/Screenshot%202026-12-09%20154851.png)

![Integration Simulation 2](Screenshots/Simulation_Lab%209/Screenshot%202026-12-09%20154903.png)

## FPGA Implementation

The vending machine was implemented on the Nexys A7-100T FPGA using the XDC constraints file to connect the Verilog signals to the physical push buttons, LEDs, clock, and seven-segment display.

### Board Testing

| Button Sequence | Expected Display | Active LEDs |
|---|---|---|
| BTND | 0000 | None |
| BTNR | 2500 | LED3 |
| BTNL, BTNR | 3005 | LED0, LED3 |
| BTNU, BTNR | 3510 | LED1, LED3 |
| BTNL, BTNU, BTNR | 4015 | LED0, LED1, LED3 |
| BTNU, BTNU, BTNR | 4520 | LED2, LED3 |
| BTNC after dispensing | 0000 | None |

The item is collected using BTNC between transactions.

## FPGA Demonstration Video

The following video demonstrates the operation of the vending machine on the Nexys A7-100T FPGA, including coin insertion, item dispensing, change calculation, and resetting the machine.

[Watch Lab 9 FPGA Demonstration](https://drive.google.com/file/d/1K6d1KsV0jq1sNX8FowiTjGmj2YLknL1r/view?usp=drivesdk)

## Conclusion

In this lab, we designed and implemented a vending machine using a Finite State Machine in Verilog. We used sequential and combinational logic to track the amount inserted, dispense an item, and calculate the correct change. We also implemented button debouncing and seven-segment display multiplexing. Each module was tested individually before being integrated into the complete design and programmed onto the FPGA. This lab helped us understand how FSMs and multiple Verilog modules work together to create a functional digital system.
