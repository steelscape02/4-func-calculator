`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/08/2026 06:50:15 AM
// Design Name: 
// Module Name: num_builder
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


module num_builder#(
    parameter MAX_DIGITS=16)
    (
    input wire clk,
    input wire rst,
    input wire clear,
    input wire [3:0] key,
    input wire backspace,
    input wire key_valid,
    output reg [MAX_DIGITS-1:0] number
    );
    // constant to ensure that we don't exceed the maximum amount
    // Create a vector of all ones, subtract the largest int from a single key, and shift it right one (/10)
    localparam [MAX_DIGITS-1:0] MAX_BEFORE_SHIFT = ({MAX_DIGITS{1'b1}} - 9) / 10;
    
    always @(posedge clk) begin
        if (rst || clear)
            number <= 0;
        else if (backspace)
            number <= number / 10;   // integer division takes care of the floor() needed for this to work
        else if (key_valid && number <= MAX_BEFORE_SHIFT && key <= 9)
            number <= number * 10 + key;         // append digit
    end
    
endmodule
