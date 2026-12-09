`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/22/2026 02:23:39 PM
// Design Name: 
// Module Name: sseg_display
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


module sseg_display(
    input [3:0] digit,
    output [6:0] seg,
    output dp
    );
    
    assign dp = 1'b1;
    assign seg = (digit == 4'h0) ? 7'b100_0000 :
                 (digit == 4'h1) ? 7'b111_1001 :
                 (digit == 4'h2) ? 7'b010_0100 :
                 (digit == 4'h3) ? 7'b011_0000 :
                 (digit == 4'h4) ? 7'b001_1001 :
                 (digit == 4'h5) ? 7'b001_0010 :
                 (digit == 4'h6) ? 7'b000_0010 :
                 (digit == 4'h7) ? 7'b111_1000 :
                 (digit == 4'h8) ? 7'b000_0000 :
                 (digit == 4'h9) ? 7'b001_1000 :
                 7'b111_1111 ;
endmodule
