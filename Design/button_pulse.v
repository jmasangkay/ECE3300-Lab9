`timescale 1ns / 1ps

module button_pulse #(
    parameter DEBOUNCE_CYCLES = 1000000
)(
    input clk,
    input reset_n,
    input btn,
    output reg pulse
);

    reg sync1;
    reg sync2;
    reg stable_btn;

    localparam WIDTH = (DEBOUNCE_CYCLES > 1) ?
                       $clog2(DEBOUNCE_CYCLES) : 1;

    reg [WIDTH-1:0] counter;

    // Synchronize button input
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            sync1 <= 0;
            sync2 <= 0;
        end
        else begin
            sync1 <= btn;
            sync2 <= sync1;
        end
    end

    // Debouncing and pulse generation
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            counter <= 0;
            stable_btn <= 0;
            pulse <= 0;
        end
        else begin
            pulse <= 0;

            if (sync2 == stable_btn) begin
                counter <= 0;
            end
            else if (counter == DEBOUNCE_CYCLES - 1) begin
                stable_btn <= sync2;
                counter <= 0;

                if (sync2)
                    pulse <= 1;
            end
            else begin
                counter <= counter + 1'b1;
            end
        end
    end

endmodule