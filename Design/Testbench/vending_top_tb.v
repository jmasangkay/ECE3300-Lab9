`timescale 1ns / 1ps

module vending_top_tb;

    reg clk = 0;
    reg btnL = 0;
    reg btnU = 0;
    reg btnR = 0;
    reg btnC = 0;
    reg btnD = 1;

    wire [7:0] an;
    wire [6:0] sseg;
    wire dp;
    wire [3:0] led;

    integer errors = 0;
    integer tests = 0;

    vending_top #(
        .DEBOUNCE_CYCLES(4),
        .REFRESH_CYCLES(4)
    ) uut (
        .clk(clk),
        .btnL(btnL),
        .btnU(btnU),
        .btnR(btnR),
        .btnC(btnC),
        .btnD(btnD),
        .an(an),
        .sseg(sseg),
        .dp(dp),
        .led(led)
    );

    always #5 clk = ~clk;

    task press_button;
        input [4:0] buttons;
        begin
            @(negedge clk);
            {btnD, btnC, btnR, btnU, btnL} = buttons;
            #200;
            {btnD, btnC, btnR, btnU, btnL} = 0;
            #200;
        end
    endtask

    task verify_outputs;
        input [5:0] expected_total;
        input [5:0] expected_change;
        input [3:0] expected_led;

        begin
            tests = tests + 1;

            if ((uut.total !== expected_total) ||
                (uut.change !== expected_change) ||
                (led !== expected_led)) begin

                errors = errors + 1;
                $display("FAIL: Test %0d", tests);

            end
            else begin

                $display("PASS: Test %0d Total=%0d Change=%0d LED=%b",
                         tests, uut.total, uut.change, led);

            end
        end
    endtask

    initial begin

        #100;
        btnD = 0;
        #200;

        verify_outputs(0, 0, 4'b0000);

        // Nickel and quarter
        press_button(5'b00001);
        verify_outputs(5, 0, 4'b0000);

        press_button(5'b00100);
        verify_outputs(30, 5, 4'b1001);

        press_button(5'b01000);
        verify_outputs(0, 0, 4'b0000);

        // Dime and quarter
        press_button(5'b00010);
        verify_outputs(10, 0, 4'b0000);

        press_button(5'b00100);
        verify_outputs(35, 10, 4'b1010);

        press_button(5'b01000);
        verify_outputs(0, 0, 4'b0000);

        // 15 cents change
        press_button(5'b00001);
        press_button(5'b00010);
        press_button(5'b00100);
        verify_outputs(40, 15, 4'b1011);

        press_button(5'b01000);
        verify_outputs(0, 0, 4'b0000);

        // 20 cents change
        press_button(5'b00010);
        press_button(5'b00010);
        press_button(5'b00100);
        verify_outputs(45, 20, 4'b1100);

        // Ignore additional coin
        press_button(5'b00001);
        verify_outputs(45, 20, 4'b1100);

        // Reset
        press_button(5'b10000);
        verify_outputs(0, 0, 4'b0000);

        // Exact payment
        press_button(5'b00100);
        verify_outputs(25, 0, 4'b1000);

        press_button(5'b01000);
        verify_outputs(0, 0, 4'b0000);

        $display("----------------------------");
        $display("Total tests: %0d", tests);
        $display("Total errors: %0d", errors);
        $display("----------------------------");

        $finish;

    end

endmodule