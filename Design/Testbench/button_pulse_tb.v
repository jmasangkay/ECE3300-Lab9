`timescale 1ns / 1ps

module button_pulse_tb;

    reg clk = 0;
    reg reset_n = 0;
    reg btn = 0;

    wire pulse;

    integer pulse_count = 0;
    integer errors = 0;
    integer tests = 0;

    button_pulse #(
        .DEBOUNCE_CYCLES(4)
    ) uut (
        .clk(clk),
        .reset_n(reset_n),
        .btn(btn),
        .pulse(pulse)
    );

    always #5 clk = ~clk;

    // Count generated pulses
    always @(posedge clk) begin
        if (pulse)
            pulse_count = pulse_count + 1;
    end

    // Check pulse count
    task check;
        input integer expected;
        begin
            tests = tests + 1;

            if (pulse_count !== expected) begin
                errors = errors + 1;
                $display("FAIL: Test %0d Expected=%0d Actual=%0d",
                         tests, expected, pulse_count);
            end
            else begin
                $display("PASS: Test %0d Pulse count=%0d",
                         tests, pulse_count);
            end
        end
    endtask

    initial begin

        // Test 1: Reset
        #20;
        reset_n = 1;
        #100;
        check(0);

        // Test 2: Normal button press
        btn = 1;
        #100;
        check(1);

        // Test 3: Hold button down
        #200;
        check(1);

        // Test 4: Release button
        btn = 0;
        #100;
        check(1);

        // Test 5: Press again
        btn = 1;
        #100;
        check(2);

        btn = 0;
        #100;

        // Test 6: Button bouncing
        btn = 1;
        #10;
        btn = 0;
        #10;
        btn = 1;
        #10;
        btn = 0;
        #100;
        check(2);

        // Test 7: Valid press after bouncing
        btn = 1;
        #100;
        check(3);

        // Test 8: Release again
        btn = 0;
        #100;
        check(3);

        $display("----------------------------");
        $display("Total tests: %0d", tests);
        $display("Total errors: %0d", errors);
        $display("----------------------------");

        $finish;

    end

endmodule