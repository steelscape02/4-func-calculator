`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/06/2026 12:55:02 PM
// Design Name: 
// Module Name: clk_gen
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


// produce 120-800 Hz clk_div
module clk_gen(
    input wire clk,
    input wire rst,
    output wire clk_div
    );
    reg [25:0] cnt;
    
    // 2**(18+1)
    assign clk_div = cnt[18];
    
    always @ (posedge clk, posedge rst)
        if(rst)
            begin
                cnt <= 0;
            end    
        else
            begin
                cnt <= cnt+1;
            end
    
endmodule
