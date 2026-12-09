`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/04/2017 03:31:52 PM
// Design Name: 
// Module Name: Keypad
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


module Keypad(
    inout [7:0] pmod_port,
    input clk,
    input clear,
    output reg [3:0] scan_hex,
    output reg [3:0] last_key0,
    output reg [3:0] last_key1,
    output reg [3:0] last_key2,
    output reg [3:0] last_key3,
    output reg [3:0] last_key4,
    output reg [3:0] last_key5,
    output reg key_press,      //was a key pressed?
    output reg [15:0] scanr,
    output col_clk
    );
    
    reg [19:0] clk_div;
    wire [1:0] col_cnt;
    reg [1:4] col;
    wire [1:4] row;
    integer i, j, index;
    reg [15:0] scan;  
    reg no_press;
    reg state;
    
    parameter key_pressed = 1'b0;
    parameter wait_for_press = 1'b1;
   
    assign pmod_port[3:0] = col; 
    assign row = pmod_port[7:4];
    assign {col_cnt, col_clk} = clk_div[19:17];
    
    initial clk_div = 0;
    always @ (posedge clk)
    begin 
      clk_div <= clk_div + 1;
    end
   
    initial col = 4'b1110;
    always @ (posedge col_clk)
    case(col_cnt)
      2'b00: col = 4'b1110;
      2'b01: col = 4'b1101;
      2'b10: col = 4'b1011;
      2'b11: col = 4'b0111;
      default: col = 4'b1110;
    endcase
   
    always @ (posedge col[1])
    begin
      scanr[0] <= !row[1];
      scanr[4] <= !row[2];
      scanr[8] <= !row[3];
      scanr[12] <= !row[4];
    end
    
    always @ (posedge col[2])
    begin
      scanr[1] <= !row[1];
      scanr[5] <= !row[2];
      scanr[9] <= !row[3];
      scanr[13] <= !row[4];
    end
    
    always @ (posedge col[3])
    begin
      scanr[2] <= !row[1];
      scanr[6] <= !row[2];
      scanr[10] <= !row[3];
      scanr[14] <= !row[4];
    end 
    
    always @ (posedge col[4])
    begin
      scanr[3] <= !row[1];
      scanr[7] <= !row[2];
      scanr[11] <= !row[3];
      scanr[15] <= !row[4];
    end 
    
    always @ (scanr)
    case (scanr) 
    16'h0000: begin no_press = 1'b1; scan_hex = 4'h0; end
    16'h0001: begin no_press = 1'b0; scan_hex = 4'h1; end
    16'h0002: begin no_press = 1'b0; scan_hex = 4'h2; end
    16'h0004: begin no_press = 1'b0; scan_hex = 4'h3; end
    16'h0008: begin no_press = 1'b0; scan_hex = 4'ha; end
    16'h0010: begin no_press = 1'b0; scan_hex = 4'h4; end
    16'h0020: begin no_press = 1'b0; scan_hex = 4'h5; end
    16'h0040: begin no_press = 1'b0; scan_hex = 4'h6; end
    16'h0080: begin no_press = 1'b0; scan_hex = 4'hb; end
    16'h0100: begin no_press = 1'b0; scan_hex = 4'h7; end
    16'h0200: begin no_press = 1'b0; scan_hex = 4'h8; end
    16'h0400: begin no_press = 1'b0; scan_hex = 4'h9; end
    16'h0800: begin no_press = 1'b0; scan_hex = 4'hc; end
    16'h1000: begin no_press = 1'b0; scan_hex = 4'h0; end
    16'h2000: begin no_press = 1'b0; scan_hex = 4'hf; end
    16'h4000: begin no_press = 1'b0; scan_hex = 4'he; end
    16'h8000: begin no_press = 1'b0; scan_hex = 4'hd; end
    endcase
      
    initial {last_key5, last_key4, last_key3, last_key2, last_key1, last_key0} = 24'h0000;
    initial state = wait_for_press;
    
    always @ (posedge col_clk, posedge clear)
    if (clear)
    begin
       state <= wait_for_press;
       key_press <= 0;
       last_key0 <= 4'h0;
       last_key1 <= 4'h0;
       last_key2 <= 4'h0;
       last_key3 <= 4'h0;
       last_key4 <= 4'h0;
       last_key5 <= 4'h0;
    end
    else
    case(state)
    wait_for_press: 
           if (no_press)
           begin 
             state <= wait_for_press;
             key_press <= 0;
           end
           else
           begin
             state <= key_pressed;
             key_press <= 1;
             last_key0 <= scan_hex;
             last_key1 <= last_key0;
             last_key2 <= last_key1;
             last_key3 <= last_key2;
             last_key4 <= last_key3;
             last_key5 <= last_key4;
           end
    key_pressed:
           if (no_press)
           begin
             state <= wait_for_press;
             key_press <= 0;
           end
           else
           begin
             state <= key_pressed;
             key_press <= 1;
           end
    endcase
endmodule
