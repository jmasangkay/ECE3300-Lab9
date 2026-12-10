`timescale 1ns / 1ps

module vending_machine(
    input clk,
    input reset_n,
    input c5,
    input c10,
    input c25,
    input item_taken,

    output dispense,
    output r5,
    output r10,
    output r20,
    output [5:0] total,
    output [5:0] change
);

    localparam S0  = 6'd0,
               S5  = 6'd5,
               S10 = 6'd10,
               S15 = 6'd15,
               S20 = 6'd20,
               S25 = 6'd25,
               S30 = 6'd30,
               S35 = 6'd35,
               S40 = 6'd40,
               S45 = 6'd45;

    reg [5:0] state;
    reg [5:0] next_state;

    // State register
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n)
            state <= S0;
        else
            state <= next_state;
    end

    // Next state logic
    always @(*) begin
        next_state = state;

        case (state)

            S0: begin
                if (c25) next_state = S25;
                else if (c10) next_state = S10;
                else if (c5) next_state = S5;
            end

            S5: begin
                if (c25) next_state = S30;
                else if (c10) next_state = S15;
                else if (c5) next_state = S10;
            end

            S10: begin
                if (c25) next_state = S35;
                else if (c10) next_state = S20;
                else if (c5) next_state = S15;
            end

            S15: begin
                if (c25) next_state = S40;
                else if (c10) next_state = S25;
                else if (c5) next_state = S20;
            end

            S20: begin
                if (c25) next_state = S45;
                else if (c10) next_state = S30;
                else if (c5) next_state = S25;
            end

            S25, S30, S35, S40, S45: begin
                if (item_taken)
                    next_state = S0;
            end

            default: next_state = S0;

        endcase
    end

    // Output logic
    assign total = state;

    assign dispense = (state >= S25);

    assign change = dispense ? state - 6'd25 : 6'd0;

    assign r5  = (state == S30) || (state == S40);

    assign r10 = (state == S35) || (state == S40);

    assign r20 = (state == S45);

endmodule