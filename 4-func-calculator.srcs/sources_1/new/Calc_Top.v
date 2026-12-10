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
    input wire [11:0] JB,
    input wire        btnC, //reset
    input wire [6:0]  seg,
    input wire [3:0]  an,
    input wire        dp
    );
    reg [1:0] operator;
    reg [15:0] operand;

    
    wire [3:0] disp_opp;
    wire [15:0] num_1, num_2;
    wire [31:0] product;
    
    reg [3:0] scan_hex;
//    reg [3:0] last_key0;
//    reg [3:0] last_key1;
//    reg [3:0] last_key2;
//    reg [3:0] last_key3;
//    reg [3:0] last_key4;
//    reg [3:0] last_key5;
    
    reg key_press;
    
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
        .key_valid(key_press),
        .operator(operator),
        .number(operand)
    );
    
    
    //operation instantiation
    opperator_top u_opp_select (.clk(clk), .sel_opp(scan_hex), .num_1(num_1), 
                                .num_2(num_2), .product(product), .disp_opp(disp_opp));
    
    //cla_32 dut (.a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));
    
    cla_32 adder_32 ();
    
endmodule
