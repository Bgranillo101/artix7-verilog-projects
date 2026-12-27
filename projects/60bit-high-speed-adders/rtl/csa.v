`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/12/2026 06:53:38 PM
// Design Name: 
// Module Name: csa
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


module csa_stage #(parameter K = 4) (
    input wire [K-1:0] a, b,
    input wire cin,
    output wire [K-1:0] s,
    output wire cout
    );
    
    wire [K-1:0] s0, s1;
    wire c0, c1;
    rca #(.K(K)) add0 (.a(a), .b(b), .cin(1'b0), .s(s0), .cout(c0));
    rca #(.K(K)) add1 (.a(a), .b(b), .cin(1'b1), .s(s1), .cout(c1));
    mux2 #(.W(K)) sel_sum (.d0(s0), .d1(s1), .sel(cin), .y(s));
    mux2 #(.W(1)) sel_cout (.d0(c0), .d1(c1), .sel(cin), .y(cout));
endmodule


module csa #(parameter N = 64) (
    input wire [N-1:0] A, B,
    input wire Cin,
    output wire [N-1:0] Sum,
    output wire Cout
    );
    
    localparam S = N / 4;
    wire [S:0] c;
    assign c[0] = Cin;
    genvar i;
    generate 
        for (i = 0; i < S; i = i + 1) begin : stage
            csa_stage #(.K(4)) u (.a(A[4*i+3 : 4*i]), .b(B[4*i+3 : 4*i]),
            .cin(c[i]), .s(Sum[4*i+3 : 4*i]), .cout(c[i+1]));
        end
    endgenerate
    assign Cout = c[S];
endmodule