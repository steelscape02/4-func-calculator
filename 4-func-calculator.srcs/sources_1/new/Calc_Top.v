`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/01/2026 01:39:25 PM
// Design Name: 
// Module Name: Calc_Top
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


module Calc_Top(
    input wire        clk,
    inout wire [7:0]  JB,  
    input wire        btnC,
    input wire [6:0]  seg,
    input wire [3:0]  an,
    input wire        dp
    );
    wire [1:0] operator;
    wire [15:0] a;
    wire [15:0] b;

    
    wire [3:0] disp_opp;
    wire [15:0] num_1, num_2;
    wire [31:0] product;
    
    wire [3:0] scan_hex;
//    reg [3:0] last_key0;
//    reg [3:0] last_key1;
//    reg [3:0] last_key2;
//    reg [3:0] last_key3;
//    reg [3:0] last_key4;
//    reg [3:0] last_key5;
    
    reg key_press_d;
    always @(posedge clk) key_press_d <= key_press;
    
    wire key_pulse = key_press & ~key_press_d;   // 1 clk wide, once per physical press
    
    // button debounce instantiation
    Keypad keypad (
        .pmod_port(JB),
        .clk(clk),
        .clear(btnC),
        .scan_hex(scan_hex),
//        .last_key0(last_key0),
//        .last_key1(last_key1),
//        .last_key2(last_key2),
//        .last_key3(last_key3),
//        .last_key4(last_key4),
//        .last_key5(last_key5),
//        .last_key6(last_key6)
        .key_press(key_press)
        );
    /*
    How to get buttons:
    - scan_hex is the last press, and last_key 0-5 are the 6 keys pressed previous to that
    - whatever option you select, the hex code stored will be the exact digit displayed on the keypad
    - Numbers should be constructed before an operation is performed
    */
    
    // input handler instantiation
    input_handler handler (
        .clk(clk),
        .rst(btnC),
        .key(scan_hex),
        .key_valid(key_pulse),
        .operator(operator),
        .a(a),
        .b(b)
    );
    
    reg [15:0] result;
    wire [15:0] adder_out, sub_out, mul_out, div_out;
    wire submit;
    assign submit = key_pulse && (scan_hex == 4'hF);
    
    // operation select MUX
    always @ (posedge clk) begin
        if(submit) begin
            case(operator)
                2'b00 : result <= adder_out;
                2'b01 : result <= sub_out;
                2'b10 : result <= mul_out;
                2'b11 : result <= div_out;
                default : ; 
            endcase
        end
        
        
    end
    
    //operation instantiation
        
    cla_32 adder_32 (.a(a), .b(b), .cin(1'b0), .sum(adder_out));
    //opperator_top u_opp_select (.clk(clk), .sel_opp(scan_hex), .num_1(num_1), 
    //                            .num_2(num_2), .product(product), .disp_opp(disp_opp));
    multiplier mult_32 (.clk(clk), .num_1(a), .num_2(b), .final_product(mul_out)); 
    divider div_32 (.clk(clk), .num_1(a), .num_2(b), .final_product(div_out));
    cla_32 adder_32 (.a(a), .b(b), .cin(0), .sum(adder_out));
    Subtract32bit subtract_32 (.a(a), .b(b), .diff(sub_out));
    
endmodule
