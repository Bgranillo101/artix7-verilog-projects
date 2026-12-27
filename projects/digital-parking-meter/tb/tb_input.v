`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/19/2026 12:16:53 PM
// Design Name: 
// Module Name: tb_input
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
module tb_input;
    reg clk100Mhz = 0, rst = 1, sw = 0;
    reg [3:0] btn = 0;
    wire [3:0] btn_pulse;
    wire sw_pulse;
    
    input_module #(4) dut (clk100Mhz, rst, sw, btn, btn_pulse, sw_pulse);
    
    always #5 clk100Mhz = ~clk100Mhz;
    
    initial begin
        #20 rst = 0;
        #50 btn[0] = 1;
        #20 btn[0] = 0;
        #20 btn[0] = 1;
        #20 btn[0] = 0;
        #20 btn[0] = 1;
        #150 btn[0] = 0;
        #100 btn[3] = 1;
        #150 btn[3] = 0;
        #100 sw = 1; 
        #200 $finish;
    end
endmodule
