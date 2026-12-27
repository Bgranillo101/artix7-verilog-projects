`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/26/2026 11:00:08 AM
// Design Name: 
// Module Name: tb_controller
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
module tb_controller;
    reg clk100Mhz = 0, rst = 1, sw_pulse = 0;
    reg [3:0] btn_pulse = 0;
    wire add_en, load15, dec_en, blank, zero, oflow;
    wire [9:0] count;
    
    controller #(4) ctrl (clk100Mhz, rst, sw_pulse, zero, btn_pulse, add_en, load15, dec_en, blank);
    datapath dp (clk100Mhz, rst, add_en, load15, dec_en, btn_pulse, count, zero, oflow);
    
    always #5 clk100Mhz = ~clk100Mhz;
    
    initial begin
        $monitor("t=%0t state=%b count=%0d", $time, ctrl.state, count);
        #20 rst = 0;
        #60 btn_pulse = 4'b0001;
        #10 btn_pulse = 0;
        #200 sw_pulse = 1;
        #10 sw_pulse = 0;
        #680 $finish;
    end
endmodule
