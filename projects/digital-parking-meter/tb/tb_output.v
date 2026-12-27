`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/26/2026 11:57:57 AM
// Design Name: 
// Module Name: tb_output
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

`timescale 1ns / 1ps
module tb_output;

    reg clk100Mhz = 0, rst = 1, blank = 0;
    reg[9:0] count = 0;
    wire [11:0] bcd;
    wire [7:0] anode;
    wire [7:1] cathode;
    wire DP;
    
    bin2bcd conv (clk100Mhz, rst, count, bcd);
    sevenseg #(4) seg (clk100Mhz, rst, bcd, blank, anode, cathode, DP);
    
    always #5 clk100Mhz = ~clk100Mhz;
    
    initial begin
        $monitor("t =%0t  count = %0d   bcd = %h", $time, count, bcd);
        
        #20 rst = 0;  count = 300; 
        #220 count = 94;
        #220 count = 999;
        #240 blank = 1;
        #100 blank = 0;
        #100 $finish;    
     end
        
endmodule
