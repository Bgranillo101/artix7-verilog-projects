`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/12/2026 06:10:18 PM
// Design Name: 
// Module Name: adder_lib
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

module full_adder(
    input wire a, b, cin,
    output wire s, cout
    );
    
    assign s = a ^ b ^ cin;
    assign cout = (a & b) | (cin & (a ^ b));
endmodule


module mux2 #(parameter W = 1) (
    input wire [W-1:0] d0, d1,
    input wire sel,
    output wire [W-1:0] y
    );
    
    assign y = sel ? d1 : d0;
endmodule


module rca #(parameter K = 4) (
    input wire [K-1:0] a, b,
    input wire cin,
    output wire [K-1:0] s,
    output wire cout
    );
    
    wire [K:0] c;
    assign c[0] = cin;
    genvar i;
    generate
        for (i = 0; i < K; i = i + 1) begin : fa_i
            full_adder fa (.a(a[i]), .b(b[i]), .cin(c[i]), .s(s[i]), .cout(c[i+1]));
        end
    endgenerate
    assign cout = c[K];
endmodule
