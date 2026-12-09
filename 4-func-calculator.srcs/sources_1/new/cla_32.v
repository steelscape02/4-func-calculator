`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 03:01:08 PM
// Design Name: 
// Module Name: cla_32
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


module cla_32 (
    input  [31:0] a, b,
    input         cin,
    output [31:0] sum,
    output        cout
);
    wire P0, G0, P1, G1;
    wire c16 = G0 | (P0 & cin);

    cla16 lo (.a(a[15:0]),  .b(b[15:0]),  .cin(cin), .sum(sum[15:0]),  .P(P0), .G(G0));
    cla16 hi (.a(a[31:16]), .b(b[31:16]), .cin(c16), .sum(sum[31:16]), .P(P1), .G(G1));

    assign cout = G1 | (P1 & c16);
endmodule
