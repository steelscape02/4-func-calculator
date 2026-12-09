`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/09/2026 03:39:42 PM
// Design Name: 
// Module Name: opperator_top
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


module opperator_top(
    input         clk,
    input  [3:0]  sel_opp,        // Connect to Keypad's scan_hex or last_key0
    input  [15:0] num_1,
    input  [15:0] num_2,
    output [31:0] product,
    output [3:0]  disp_opp       // Outputs 4'hA, 4'hB, 4'hC, or 4'hD for 7-segment display
    );

    // Internal wires for sub-module outputs
    wire [31:0] add_out;
    wire [31:0] sub_out;
    wire [31:0] mult_out;
    wire [31:0] div_out;

    // Register to hold the active operation (4'hA, 4'hB, 4'hC, or 4'hD)
    reg  [3:0]  active_opp;

    // Internal regs for case statement output routing
    reg  [31:0] product_reg;
    reg  [3:0]  disp_opp_reg;

    assign product  = product_reg;
    assign disp_opp = disp_opp_reg;

    // -------------------------------------------------------------------------
    // Latch Valid Operator Keys (A, B, C, D) from Keypad
    initial active_opp = 4'hA; // Default to Addition on startup

    always @(posedge clk) begin
        // Only update active_op when A, B, C, or D is pressed; ignore digits 0-9
        case (sel_opp)
            4'hA, 4'hB, 4'hC, 4'hD: active_opp <= sel_opp;
        endcase
    end

    // -------------------------------------------------------------------------
    // Instantiated Arithmetic Modules
    
    // 1. Addition Module Placeholder (Key A = 4'hA)
    // adder u_add (
    //     .clk           (clk),
    //     .num_1         (num_1),
    //     .num_2         (num_2),
    //     .final_product (add_out)
    // );
   
    // 2. Subtraction Module Placeholder (Key B = 4'hB)
    // subtractor u_sub (
    //     .clk           (clk),
    //     .num_1         (num_1),
    //     .num_2         (num_2),
    //     .final_product (sub_out)
    // );
    

    // 3. Multiplier Module (Key C = 4'hC)
    multiplier u_mult (
        .clk           (clk),
        .num_1         (num_1),
        .num_2         (num_2),
        .final_product (mult_out)
    );

    // 4. Divider Module (Key D = 4'hD)
    divider u_div (
        .clk           (clk),
        .num_1         (num_1),
        .num_2         (num_2),
        .final_product (div_out)
    );

    // -------------------------------------------------------------------------
    // Output Selection Case Statement
    always @(*) begin
        case (active_opp)
            4'hA: begin // Key A: Addition
                product_reg  = add_out;
                disp_opp_reg = 4'hA;
            end
            4'hB: begin // Key B: Subtraction
                product_reg  = sub_out;
                disp_opp_reg = 4'hB;
            end
            4'hC: begin // Key C: Multiplication
                product_reg  = mult_out;
                disp_opp_reg = 4'hC;
            end
            4'hD: begin // Key D: Division
                product_reg  = div_out;
                disp_opp_reg = 4'hD;
            end
            default: begin
                product_reg  = 32'd0;
                disp_opp_reg = 4'hA;
            end
        endcase
    end

endmodule