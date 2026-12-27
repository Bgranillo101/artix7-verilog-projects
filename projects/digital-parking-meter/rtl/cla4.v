`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/19/2026 01:03:53 PM
// Design Name: 
// Module Name: cla4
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


module cla4(
    input [3:0] a, b,
    input cin,
    output [3:0] sum,
    output P, G
    );
    
    wire [3:0] g = a & b;
    wire [3:0] p = a ^ b;
    wire c1 = g[0] | (p[0] & cin);
    wire c2 = g[1] | (p[1] & g[0]) | (p[1] & p[0] & cin);
    wire c3 = g[2] | (p[2] & g[1]) | (p[2] & p[1] & g[0]) | (p[2] & p[1] & p[0] & cin);
    assign sum = p ^ {c3, c2, c1, cin};
    assign P = &p;
    assign G = g[3] | (p[3] & g[2]) | (p[3] & p[2] & g[1]) | (p[3] & p[2] & p[1] & g[0]);
endmodule

module cla16(
    input [15:0] a, b,
    input cin,
    output [15:0] sum,
    output cout
    );
    
    wire [3:0] P, G;
    
    wire c4 = G[0] | (P[0] & cin);
    wire c8 = G[1] | (P[1] & G[0]) | (P[1] & P[0] & cin);
    wire c12 = G[2] | (P[2] & G[1]) | (P[2] & P[1] & G[0]) | (P[2] & P[1] & P[0] & cin);
    
    assign cout = G[3] | (P[3] & G[2]) | (P[3] & P[2] & G[1]) | (P[3] & P[2] & P[1] & G[0]) | (P[3] & P[2] & P[1] & P[0] & cin);
    
    cla4 b0(a[3:0],   b[3:0],   cin, sum[3:0],   P[0], G[0]);
    cla4 b1(a[7:4],   b[7:4],   c4,  sum[7:4],   P[1], G[1]);
    cla4 b2(a[11:8],  b[11:8],  c8,  sum[11:8],  P[2], G[2]);
    cla4 b3(a[15:12], b[15:12], c12, sum[15:12], P[3], G[3]);
    
endmodule