`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Jackson Scott
// 
// Create Date: 12/08/2026 12:17:32 PM
// Design Name: 
// Module Name: Subtract32bit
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


module Subtract32bit(
    input  wire [15:0] a,       // Minuend
    input  wire [15:0] b,       // Subtrahend
    output wire [15:0] diff,   
    output wire        carry   
);

    wire [16:0] full_diff;

    assign full_diff = {1'b0, a} - {1'b0, b};
    assign diff      = full_diff[15:0];
    assign carry    = full_diff[16];


endmodule
