`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/16/2026 06:24:45 PM
// Design Name: 
// Module Name: vwcsa_top60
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


module vwcsa_top60(
    input wire clk,
    input wire [59:0] A, B,
    input wire Cin,
    output reg [59:0] Sum,
    output reg Cout
    );
    
    reg [59:0] a_r, b_r;
    reg cin_r;
    wire [59:0] sum_w;
    wire cout_w;
    
    vwcsa #(.N(60)) adder (.A(a_r), .B(b_r), .Cin(cin_r), .Sum(sum_w), .Cout(cout_w));
    
    always @(posedge clk) begin
        a_r <= A;
        b_r <= B;
        cin_r <= Cin;
        Sum <= sum_w;
        Cout <= cout_w;
    end
endmodule