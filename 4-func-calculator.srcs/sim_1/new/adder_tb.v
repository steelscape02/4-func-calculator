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


module tb;
    reg  [31:0] a, b;
    reg         cin;
    wire [31:0] sum;
    wire        cout;
    integer     i, errors = 0;

    cla_32 dut (.a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));

    initial begin
        for (i = 0; i < 100000; i = i + 1) begin
            a = $urandom; b = $urandom; cin = $urandom;
            #1;
            if ({cout, sum} !== a + b + cin) begin
                errors = errors + 1;
                $display("FAIL: %h + %h + %b = %h%h", a, b, cin, cout, sum);
            end
        end
        // corner cases
        a = 32'hFFFFFFFF; b = 32'h0; cin = 1; #1;
        if ({cout, sum} !== 33'h1_0000_0000) errors = errors + 1;
        $display("Done, errors = %0d", errors);
        $finish;
    end
endmodule
