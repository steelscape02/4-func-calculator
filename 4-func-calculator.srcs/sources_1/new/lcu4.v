`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/08/2026 06:37:06 PM
// Design Name: 
// Module Name: lcu4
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


module lcu4 (
    input  [3:0] P, G,
    input        cin,
    output [3:0] c,        // carry INTO each group
    output       Pout, Gout
);
    assign c[0] = cin;
    assign c[1] = G[0] | (P[0] & cin);
    assign c[2] = G[1] | (P[1] & G[0]) | (P[1] & P[0] & cin);
    assign c[3] = G[2] | (P[2] & G[1]) | (P[2] & P[1] & G[0])
                       | (P[2] & P[1] & P[0] & cin);

    assign Pout = &P;
    assign Gout = G[3] | (P[3] & G[2]) | (P[3] & P[2] & G[1])
                       | (P[3] & P[2] & P[1] & G[0]);
endmodule
