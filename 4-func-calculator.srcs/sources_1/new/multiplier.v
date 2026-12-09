`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/09/2026 03:49:12 PM
// Design Name: 
// Module Name: multiplier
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


module multiplier(
    input         clk,
    input  [15:0] num_1,
    input  [15:0] num_2,
    output [31:0] final_product
    );
    
    // Combinational partial products (16 rows of 32 bits)
    reg [31:0] p [0:15];
    
    // Registers for D Flip-Flops across 3 pipeline stages
    reg [31:0] pip1 [0:7];
    reg [31:0] pip2 [0:3];
    reg [31:0] pip3 [0:1];
    
    integer i;
    
    // Find partial products
    always @(*) begin
        for (i = 0; i < 16; i = i + 1) begin
            p[i] = ({16{num_2[i]}} & num_1[15:0]) << i;
        end
    end
   
    // First pipeline block using D Flip-Flops (16 -> 8)
    always @(posedge clk) begin
        for (i = 0; i < 8; i = i + 1) begin
            pip1[i] <= p[2*i] + p[2*i + 1];
        end
    end
    
    // Second layer for D Flip-Flops (8 -> 4)
    always @(posedge clk) begin
        for (i = 0; i < 4; i = i + 1) begin
            pip2[i] <= pip1[2*i] + pip1[2*i + 1];
        end
    end
    
    // Third layer for D Flip-Flops (4 -> 2)
    always @(posedge clk) begin
        pip3[0] <= pip2[0] + pip2[1];
        pip3[1] <= pip2[2] + pip2[3];
    end
        
    // Final product
    assign final_product = pip3[0] + pip3[1];
    
endmodule