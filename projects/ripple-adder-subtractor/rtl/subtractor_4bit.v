`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/21/2026 12:53:21 PM
// Design Name: 
// Module Name: subtractor_4bit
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


module subtractor_4bit(
    input [3:0] A,
    input [3:0] B,
    input Bin,
    output [3:0] Diff,
    output Bout
    );
    
    wire b1, b2, b3;
   
    full_subtractor fs0 (A[0], B[0], Bin, Diff[0], b1);
    full_subtractor fs1 (A[1], B[1], b1, Diff[1], b2);
    full_subtractor fs2 (A[2], B[2], b2, Diff[2], b3);
    full_subtractor fs3 (A[3], B[3], b3, Diff[3], Bout);
    
    
endmodule
