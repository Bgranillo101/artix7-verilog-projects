`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/16/2026 07:51:03 PM
// Design Name: 
// Module Name: cba8_board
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


module cba8_board(
    input wire [15:0] SW,
    output wire [15:0] LED
    );
    
    cba # (.N(8)) adder (
        .A (SW[15:8]),
        .B (SW[7:0]),
        .Cin (1'b0),
        .Sum (LED[7:0]),
        .Cout(LED[8])
    );
    assign LED[15:9] = 7'b0;
    
endmodule
