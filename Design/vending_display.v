`timescale 1ns / 1ps

module vending_display #(
    parameter REFRESH_CYCLES = 100000
)(
    input clk,
    input reset_n,
    input [5:0] total,
    input [5:0] change,

    output reg [7:0] an,
    output reg [6:0] sseg,
    output dp
);

    reg [31:0] counter;
    reg [1:0] digit_select;
    reg [3:0] digit;

    wire [3:0] total_tens;
    wire [3:0] total_ones;
    wire [3:0] change_tens;
    wire [3:0] change_ones;

    // Convert binary values to decimal digits
    assign total_tens = total / 10;
    assign total_ones = total % 10;

    assign change_tens = change / 10;
    assign change_ones = change % 10;

    // Disable decimal point
    assign dp = 1'b1;

    // Refresh counter
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            counter <= 0;
            digit_select <= 0;
        end
        else if (counter == REFRESH_CYCLES - 1) begin
            counter <= 0;
            digit_select <= digit_select + 1'b1;
        end
        else begin
            counter <= counter + 1'b1;
        end
    end

    // Select active digit
    always @(*) begin
        case (digit_select)

            2'b00: begin
                an = 8'b11111110;
                digit = change_ones;
            end

            2'b01: begin
                an = 8'b11111101;
                digit = change_tens;
            end

            2'b10: begin
                an = 8'b11111011;
                digit = total_ones;
            end

            2'b11: begin
                an = 8'b11110111;
                digit = total_tens;
            end

            default: begin
                an = 8'b11111111;
                digit = 0;
            end

        endcase
    end

    // Seven-segment decoder
    always @(*) begin
        case (digit)

            4'd0: sseg = 7'b1000000;
            4'd1: sseg = 7'b1111001;
            4'd2: sseg = 7'b0100100;
            4'd3: sseg = 7'b0110000;
            4'd4: sseg = 7'b0011001;
            4'd5: sseg = 7'b0010010;
            4'd6: sseg = 7'b0000010;
            4'd7: sseg = 7'b1111000;
            4'd8: sseg = 7'b0000000;
            4'd9: sseg = 7'b0010000;

            default: sseg = 7'b1111111;

        endcase
    end

endmodule