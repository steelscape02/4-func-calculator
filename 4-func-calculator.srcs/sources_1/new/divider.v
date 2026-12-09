`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/08/2026 12:19:36 PM
// Design Name: 
// Module Name: divider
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


module divider(
    input             clk,
    input      [15:0] num_1,          // Dividend (A)
    input      [15:0] num_2,          // Divisor  (B)
    output reg [31:0] final_product   // [31:19] = 0, [18:16] = 3-bit Remainder, [15:0] = Quotient
    );

    integer i;
    reg [15:0] rem;          // Holds partial remainder between rows
    reg [15:0] quot;         // Holds quotient bits (Q)
    reg [15:0] minuend;      // Shifted partial remainder + next dividend bit
    reg [16:0] sub_result;   // 17-bit result to capture borrow/carry-out

    always @(posedge clk) begin
        if (num_2 == 16'd0) begin
            // Handle divide-by-zero cleanly
            final_product <= 32'd0;
        end else begin
            rem  = 16'd0;
            quot = 16'd0;

            // Iterate from MSB (bit 15) down to LSB (bit 0)
            for (i = 15; i >= 0; i = i - 1) begin
                // 1. Shift previous remainder left and bring down next num_1 bit
                minuend = {rem[14:0], num_1[i]};

                // 2. Two's complement subtraction: minuend - num_2
                sub_result = {1'b0, minuend} + {1'b0, ~num_2} + 17'd1;

                // 3. Check borrow (sub_result[16] == 1 means no borrow, minuend >= num_2)
                if (sub_result[16] == 1'b1) begin
                    quot[i] = 1'b1;              // Inverter output = 1
                    rem     = sub_result[15:0];  // Mux selects subtractor difference
                end else begin
                    quot[i] = 1'b0;              // Inverter output = 0
                    rem     = minuend;           // Mux selects restored minuend
                end
            end

            // Pack 13 zero-pad bits, 3-bit remainder, and 16-bit quotient into 32 bits
            final_product <= {13'd0, rem[2:0], quot};
        end
    end

endmodule

