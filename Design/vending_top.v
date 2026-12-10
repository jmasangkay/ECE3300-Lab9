`timescale 1ns / 1ps

module vending_top #(
    parameter DEBOUNCE_CYCLES = 1000000,
    parameter REFRESH_CYCLES = 100000
)(
    input clk,
    input btnL,
    input btnU,
    input btnR,
    input btnC,
    input btnD,

    output [7:0] an,
    output [6:0] sseg,
    output dp,
    output [3:0] led
);

    wire reset_n;

    wire c5;
    wire c10;
    wire c25;
    wire item_taken;

    wire dispense;
    wire r5;
    wire r10;
    wire r20;

    wire [5:0] total;
    wire [5:0] change;

    // Reset button
    assign reset_n = ~btnD;

    // Nickel button
    button_pulse #(
        .DEBOUNCE_CYCLES(DEBOUNCE_CYCLES)
    ) nickel_button (
        .clk(clk),
        .reset_n(reset_n),
        .btn(btnL),
        .pulse(c5)
    );

    // Dime button
    button_pulse #(
        .DEBOUNCE_CYCLES(DEBOUNCE_CYCLES)
    ) dime_button (
        .clk(clk),
        .reset_n(reset_n),
        .btn(btnU),
        .pulse(c10)
    );

    // Quarter button
    button_pulse #(
        .DEBOUNCE_CYCLES(DEBOUNCE_CYCLES)
    ) quarter_button (
        .clk(clk),
        .reset_n(reset_n),
        .btn(btnR),
        .pulse(c25)
    );

    // Item taken button
    button_pulse #(
        .DEBOUNCE_CYCLES(DEBOUNCE_CYCLES)
    ) taken_button (
        .clk(clk),
        .reset_n(reset_n),
        .btn(btnC),
        .pulse(item_taken)
    );

    // Vending machine FSM
    vending_machine controller (
        .clk(clk),
        .reset_n(reset_n),
        .c5(c5),
        .c10(c10),
        .c25(c25),
        .item_taken(item_taken),
        .dispense(dispense),
        .r5(r5),
        .r10(r10),
        .r20(r20),
        .total(total),
        .change(change)
    );

    // Seven-segment display
    vending_display #(
        .REFRESH_CYCLES(REFRESH_CYCLES)
    ) display_controller (
        .clk(clk),
        .reset_n(reset_n),
        .total(total),
        .change(change),
        .an(an),
        .sseg(sseg),
        .dp(dp)
    );

    // LED assignments
    assign led[0] = r5;
    assign led[1] = r10;
    assign led[2] = r20;
    assign led[3] = dispense;

endmodule