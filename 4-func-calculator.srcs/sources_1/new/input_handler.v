`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/09/2026 04:04:04 PM
// Design Name: 
// Module Name: input_handler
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


module input_handler #(
    parameter MAX_DIGITS=16)
    (
    input wire clk,
    input wire rst,
    input wire [3:0] key,
    input wire key_valid,
    output reg [1:0] operator,
    output reg [MAX_DIGITS-1:0] a,
    output reg [MAX_DIGITS-1:0] b
    );
    wire backspace;
    reg [MAX_DIGITS-1:0] number;
    
    num_builder builder (
        .clk(clk),
        .rst(rst),
        .key(key),
        .backspace(backspace),
        .key_valid(key_valid),
        .number(number));
       
    //operator and backspace handling
    
    assign backspace = key_valid && (key == 4'hE);
    
    /*
        As a reference, the operator coding is as follows:
            0 -> ADD
            1 -> SUB
            2 -> DIV
            3 -> MUL
    */
    always @(posedge clk) begin
        if (rst)
            operator <= 2'b00;
        else if (key_valid) begin
            case (key)
                4'hA: operator <= 2'b00;   // ADD
                4'hB: operator <= 2'b01;   // SUB
                4'hC: operator <= 2'b10;   // DIV
                4'hD: operator <= 2'b11;   // MUL
                default: ;              
            endcase
    end
end
        
endmodule
