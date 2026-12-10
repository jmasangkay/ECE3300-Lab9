`timescale 1ns / 1ps

module vending_machine_tb;

    reg clk = 0;
    reg reset_n = 0;
    reg c5 = 0;
    reg c10 = 0;
    reg c25 = 0;
    reg item_taken = 0;

    wire dispense;
    wire r5, r10, r20;
    wire [5:0] total;
    wire [5:0] change;

    integer errors = 0;
    integer tests = 0;

    vending_machine uut (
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

    always #5 clk = ~clk;

    // Insert a coin
    task insert_coin;
        input integer coin;
        begin
            @(negedge clk);

            c5  = (coin == 5);
            c10 = (coin == 10);
            c25 = (coin == 25);

            @(negedge clk);

            c5 = 0;
            c10 = 0;
            c25 = 0;
        end
    endtask

    // Collect the item
    task take_item;
        begin
            @(negedge clk);
            item_taken = 1;

            @(negedge clk);
            item_taken = 0;
        end
    endtask

    // Check expected outputs
    task check;
        input [5:0] exp_total;
        input [5:0] exp_change;
        input exp_dispense;
        input exp_r5;
        input exp_r10;
        input exp_r20;

        begin
            tests = tests + 1;

            if (total !== exp_total ||
                change !== exp_change ||
                dispense !== exp_dispense ||
                r5 !== exp_r5 ||
                r10 !== exp_r10 ||
                r20 !== exp_r20) begin

                errors = errors + 1;

                $display("FAIL: Test %0d", tests);
                $display("Total=%0d Change=%0d Dispense=%b",
                         total, change, dispense);
            end

            else begin
                $display("PASS: Test %0d Total=%0d Change=%0d",
                         tests, total, change);
            end
        end
    endtask

    initial begin

        #20;
        reset_n = 1;

        // Test initial reset
        check(0, 0, 0, 0, 0, 0);

        // Test quarter
        insert_coin(25);
        check(25, 0, 1, 0, 0, 0);

        take_item;
        check(0, 0, 0, 0, 0, 0);

        // Test five nickels
        insert_coin(5);
        check(5, 0, 0, 0, 0, 0);

        insert_coin(5);
        check(10, 0, 0, 0, 0, 0);

        insert_coin(5);
        check(15, 0, 0, 0, 0, 0);

        insert_coin(5);
        check(20, 0, 0, 0, 0, 0);

        insert_coin(5);
        check(25, 0, 1, 0, 0, 0);

        take_item;
        check(0, 0, 0, 0, 0, 0);

        // Test 5 cents change
        insert_coin(5);
        insert_coin(25);
        check(30, 5, 1, 1, 0, 0);

        take_item;

        // Test 10 cents change
        insert_coin(10);
        insert_coin(25);
        check(35, 10, 1, 0, 1, 0);

        take_item;

        // Test 15 cents change
        insert_coin(10);
        insert_coin(5);
        insert_coin(25);
        check(40, 15, 1, 1, 1, 0);

        take_item;

        // Test 20 cents change
        insert_coin(10);
        insert_coin(10);
        insert_coin(25);
        check(45, 20, 1, 0, 0, 1);

        // Test ignoring coins while dispensing
        insert_coin(5);
        check(45, 20, 1, 0, 0, 1);

        // Test waiting for item collection
        #50;
        check(45, 20, 1, 0, 0, 1);

        take_item;
        check(0, 0, 0, 0, 0, 0);

        // Test another transaction
        insert_coin(10);
        insert_coin(10);
        insert_coin(10);
        check(30, 5, 1, 1, 0, 0);

        take_item;
        check(0, 0, 0, 0, 0, 0);

        $display("----------------------------");
        $display("Total tests: %0d", tests);
        $display("Total errors: %0d", errors);
        $display("----------------------------");

        $finish;

    end

endmodule