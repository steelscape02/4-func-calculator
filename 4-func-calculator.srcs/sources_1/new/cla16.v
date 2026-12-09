`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/08/2026 06:37:49 PM
// Design Name: 
// Module Name: cla16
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


module cla16 (
    input  [15:0] a, b,
    input         cin,
    output [15:0] sum,
    output        P, G
);
    wire [3:0] gp, gg, gc;

    lcu4 lcu (.P(gp), .G(gg), .cin(cin), .c(gc), .Pout(P), .Gout(G));

    genvar i;
    generate
        for (i = 0; i < 4; i = i + 1) begin : blk
            cla4 u (
                .a(a[4*i +: 4]), .b(b[4*i +: 4]),
                .cin(gc[i]),
                .sum(sum[4*i +: 4]),
                .P(gp[i]), .G(gg[i])
            );
        end
    endgenerate
endmodule
