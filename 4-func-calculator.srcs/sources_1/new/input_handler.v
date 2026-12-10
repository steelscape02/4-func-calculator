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
    output reg ready,
    output reg [MAX_DIGITS-1:0] a,
    output reg [MAX_DIGITS-1:0] b
    );
    wire backspace;
    wire [MAX_DIGITS-1:0] number;
    reg phase;
    
    assign backspace = key_valid && (key == 4'hE);
    wire is_operator = key_valid && (key >= 4'hA) && (key <= 4'hD);
    
    num_builder builder (
        .clk(clk),
        .rst(rst),
        .clear(is_operator),
        .key(key),
        .backspace(backspace),
        .key_valid(key_valid),
        .number(number));
       
    //operator and backspace handling
    
    
    
    /* Operator coding: 0 ADD, 1 SUB, 2 DIV, 3 MUL */
    always @(posedge clk) begin
        if (rst) begin
            operator <= 2'b00;
            phase    <= 1'b0;
            a        <= {MAX_DIGITS{1'b0}};
            b        <= {MAX_DIGITS{1'b0}};
        end else begin
            // Phase-based operand tracking
            if (!phase) a <= number;
            else        b <= number;

            if (is_operator) begin
                case (key)
                    4'hA: operator <= 2'b00;
                    4'hB: operator <= 2'b01;
                    4'hC: operator <= 2'b10;
                    4'hD: operator <= 2'b11;
                    default: ;   // hold
                endcase
                phase <= 1'b1;   // A is now frozen, start building B
            end
        end
end
        
endmodule
