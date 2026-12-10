`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/08/2026 06:38:45 PM
// Design Name: 
// Module Name: adder_tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


`timescale 1ns / 1ps

module Calc_Top_tb;

    localparam [3:0] KEY_ADD    = 4'hA;
    localparam [3:0] KEY_SUB    = 4'hB;
    localparam [3:0] KEY_SUBMIT = 4'hF;

    // Set to 0 to skip the "handler built the number I typed" check
    localparam CHECK_DECIMAL_INPUT = 1;

    // How many clocks key_press stays high per keypress.
    // 1 = single pulse; real hardware holds it for many cycles.
    integer hold_cycles = 1;

    // ---------------- DUT ----------------
    reg         clk  = 0;
    reg         btnC = 0;
    tri  [7:0]  JB;            // idle keypad: rows pulled high (no key down)
    pullup (JB[4]); pullup (JB[5]); pullup (JB[6]); pullup (JB[7]);

    wire [6:0]  seg = 0;
    wire [3:0]  an  = 0;
    wire        dp  = 0;

    Calc_Top dut (
        .clk (clk),
        .JB  (JB),
        .btnC(btnC),
        .seg (seg),
        .an  (an),
        .dp  (dp)
    );

    always #5 clk = ~clk;      // 100 MHz

    integer errors = 0;
    integer tests  = 0;

    // ---------------- Keypress injection ----------------
    task press_key(input [3:0] k);
        begin
            @(negedge clk);
            force dut.scan_hex  = k;
            force dut.key_press = 1'b1;
            repeat (hold_cycles) @(negedge clk);
            force dut.key_press = 1'b0;
            repeat (3) @(negedge clk);
        end
    endtask

    task type_number(input integer value);
        integer divisor, started, digit;
        begin
            divisor = 10000;
            started = 0;
            if (value == 0) press_key(4'h0);
            else begin
                while (divisor > 0) begin
                    digit = (value / divisor) % 10;
                    if (digit != 0 || started) begin
                        press_key(digit[3:0]);
                        started = 1;
                    end
                    divisor = divisor / 10;
                end
            end
        end
    endtask

    task do_reset;
        begin
            release dut.scan_hex;
            release dut.key_press;
            @(negedge clk);
            btnC = 1;
            repeat (4) @(negedge clk);
            btnC = 0;
            repeat (4) @(negedge clk);
        end
    endtask

    task run_calc(input integer a_val, input [3:0] op_key, input integer b_val,
                  input [15:0] expected, input [255:0] name);
        reg [15:0] got_a, got_b;
        begin
            tests = tests + 1;
            do_reset;

            type_number(a_val);
            press_key(op_key);
            type_number(b_val);

            got_a = dut.a;
            got_b = dut.b;
            press_key(KEY_SUBMIT);
            repeat (4) @(negedge clk);

            if (CHECK_DECIMAL_INPUT) begin
                if (got_a !== a_val[15:0] || got_b !== b_val[15:0]) begin
                    errors = errors + 1;
                    $display("[%0t] FAIL INPUT  %0s: typed %0d,%0d -> handler a=%0d b=%0d",
                             $time, name, a_val, b_val, got_a, got_b);
                end
            end

            if ((op_key == KEY_ADD && dut.operator !== 2'b00) ||
                (op_key == KEY_SUB && dut.operator !== 2'b01)) begin
                errors = errors + 1;
                $display("[%0t] FAIL OPER   %0s: operator=%b", $time, name, dut.operator);
            end

            if (dut.result !== expected) begin
                errors = errors + 1;
                $display("[%0t] FAIL RESULT %0s: %0d op %0d expected %0d, got %0d",
                         $time, name, a_val, b_val, expected, dut.result);
            end else
                $display("[%0t] PASS        %0s: %0d op %0d = %0d",
                         $time, name, a_val, b_val, dut.result);

            release dut.scan_hex;
            release dut.key_press;
        end
    endtask

    // ---------------- Tests ----------------
    initial begin
        $display("=== Calc_Top add/sub testbench ===");
        repeat (5) @(negedge clk);

        // ---- Addition ----
        run_calc(0,     KEY_ADD, 0,     16'd0,     "add 0+0");
        run_calc(1,     KEY_ADD, 1,     16'd2,     "add 1+1");
        run_calc(5,     KEY_ADD, 7,     16'd12,    "add 5+7");
        run_calc(9,     KEY_ADD, 1,     16'd10,    "add 9+1");
        run_calc(99,    KEY_ADD, 1,     16'd100,   "add 99+1");
        run_calc(123,   KEY_ADD, 456,   16'd579,   "add 123+456");
        run_calc(1000,  KEY_ADD, 2345,  16'd3345,  "add 4-digit");
        run_calc(32767, KEY_ADD, 1,     16'd32768, "add cross bit15");
        run_calc(65535, KEY_ADD, 1,     16'd0,     "add overflow wrap");
        run_calc(255,   KEY_ADD, 1,     16'd256,   "add cross byte");

        // ---- Subtraction ----
        run_calc(0,     KEY_SUB, 0,     16'd0,     "sub 0-0");
        run_calc(9,     KEY_SUB, 4,     16'd5,     "sub 9-4");
        run_calc(100,   KEY_SUB, 1,     16'd99,    "sub 100-1");
        run_calc(500,   KEY_SUB, 500,   16'd0,     "sub equal");
        run_calc(1234,  KEY_SUB, 234,   16'd1000,  "sub 1234-234");
        run_calc(256,   KEY_SUB, 1,     16'd255,   "sub cross byte");
        run_calc(5,     KEY_SUB, 10,    16'hFFFB,  "sub negative wrap");
        run_calc(0,     KEY_SUB, 1,     16'hFFFF,  "sub 0-1 wrap");

        // ---- Held keys (models real keypad: key_press stays high) ----
        $display("--- held keys: each press should register once ---");
        hold_cycles = 40;
        run_calc(12, KEY_ADD, 34, 16'd46, "held add 12+34");
        run_calc(90, KEY_SUB, 45, 16'd45, "held sub 90-45");
        hold_cycles = 1;

        // ---- Reset mid-entry ----
        $display("--- reset mid-entry ---");
        tests = tests + 1;
        do_reset;
        type_number(77);
        press_key(KEY_ADD);
        release dut.scan_hex; release dut.key_press;
        btnC = 1; repeat (4) @(negedge clk); btnC = 0; repeat (2) @(negedge clk);
        if (dut.a !== 16'd0 || dut.b !== 16'd0) begin
            errors = errors + 1;
            $display("FAIL reset: a=%0d b=%0d (expected 0)", dut.a, dut.b);
        end else $display("PASS        reset clears a and b");

        $display("=================================");
        $display("Tests: %0d   Errors: %0d", tests, errors);
        $display(errors == 0 ? "ALL TESTS PASSED" : "SOME TESTS FAILED");
        $display("=================================");
        $finish;
    end

    initial begin
        #20_000_000;
        $display("TIMEOUT");
        $finish;
    end

    initial begin
        $dumpfile("Calc_Top_tb.vcd");
        $dumpvars(0, Calc_Top_tb);
    end

endmodule
