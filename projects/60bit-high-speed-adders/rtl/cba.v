`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/12/2026 06:27:57 PM
// Design Name: 
// Module Name: cba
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


module cba_stage #(parameter K =4)(
    input wire [K-1:0] a, b,
    input wire cin,
    output wire [K-1:0] s,
    output wire cout
    );
    
    wire ripple_count;
    wire [K-1:0] p = a ^ b;
    wire P = &p; 
    rca #(.K(K)) adder (.a(a), .b(b), .cin(cin), .s(s), .cout(ripple_count));
    mux2 #(.W(1)) bypass (.d0(ripple_count), .d1(cin), .sel(P), .y(cout));
endmodule


module cba #(parameter N = 64) (
input wire [N-1:0] A, B, 
input wire Cin,
output wire [N-1:0] Sum,
output wire Cout
);

    localparam S = N/4;
    wire [S:0] c;
    assign c[0] = Cin;
    genvar i;
    
    generate 
        for (i = 0; i < S; i = i + 1) begin : stage
            cba_stage #(.K(4)) u (.a(A[4*i+3 : 4*i]), .b(B[4*i+3 : 4*i]),
            .cin(c[i]), .s(Sum[4*i+3 : 4*i]), .cout(c[i+1]));
            
        end
    endgenerate
    
    assign Cout = c[S];
endmodule
