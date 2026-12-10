`timescale 1ns / 1ps

module vending_display_tb;

    reg clk = 0;
    reg reset_n = 0;
    reg [5:0] total = 0;
    reg [5:0] change = 0;

    wire [7:0] an;
    wire [6:0] sseg;
    wire dp;

    integer tests = 0;
    integer errors = 0;

    vending_display #(
        .REFRESH_CYCLES(4)
    ) uut (
        .clk(clk),
        .reset_n(reset_n),
        .total(total),
        .change(change),
        .an(an),
        .sseg(sseg),
        .dp(dp)
    );

    always #5 clk = ~clk;

    // Expected seven-segment patterns
    function [6:0] decode;
        input integer digit;
        begin
            case (digit)
                0: decode = 7'b1000000;
                1: decode = 7'b1111001;
                2: decode = 7'b0100100;
                3: decode = 7'b0110000;
                4: decode = 7'b0011001;
                5: decode = 7'b0010010;
                6: decode = 7'b0000010;
                7: decode = 7'b1111000;
                8: decode = 7'b0000000;
                9: decode = 7'b0010000;
                default: decode = 7'b1111111;
            endcase
        end
    endfunction

    // Check all four display digits
    task check_display;
        input integer exp_total;
        input integer exp_change;

        integer i;
        integer expected_digit;
        reg [3:0] seen;

        begin

            @(negedge clk);

            total = exp_total;
            change = exp_change;
            seen = 0;

            for (i = 0; i < 16; i = i + 1) begin

                @(negedge clk);

                case (an)

                    8'b11111110: begin
                        expected_digit = exp_change % 10;
                        seen[0] = 1;
                    end

                    8'b11111101: begin
                        expected_digit = exp_change / 10;
                        seen[1] = 1;
                    end

                    8'b11111011: begin
                        expected_digit = exp_total % 10;
                        seen[2] = 1;
                    end

                    8'b11110111: begin
                        expected_digit = exp_total / 10;
                        seen[3] = 1;
                    end

                    default: expected_digit = -1;

                endcase

                tests = tests + 1;

                if (expected_digit == -1 ||
                    sseg !== decode(expected_digit) ||
                    dp !== 1'b1) begin

                    errors = errors + 1;

                    $display("FAIL: Total=%0d Change=%0d",
                             exp_total, exp_change);
                end

            end

            tests = tests + 1;

            if (seen !== 4'b1111) begin
                errors = errors + 1;
                $display("FAIL: Missing display digit");
            end
            else begin
                $display("Checked display: %02d%02d",
                         exp_total, exp_change);
            end

        end
    endtask

    initial begin

        #20;
        reset_n = 1;

        check_display(0, 0);
        check_display(5, 0);
        check_display(10, 0);
        check_display(15, 0);
        check_display(20, 0);
        check_display(25, 0);
        check_display(30, 5);
        check_display(35, 10);
        check_display(40, 15);
        check_display(45, 20);

        $display("----------------------------");
        $display("Total tests: %0d", tests);
        $display("Total errors: %0d", errors);
        $display("----------------------------");

        $finish;

    end

endmodule