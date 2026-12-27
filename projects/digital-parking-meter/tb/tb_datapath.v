`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/19/2026 02:06:58 PM
// Design Name: 
// Module Name: tb_datapath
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
module tb_datapath; 
    reg clk100Mhz = 0, rst = 1, add_en = 0, load15 = 0, dec_en = 0;
    reg [3:0] btn_pulse = 0;
    wire [9:0] count;
    wire zero, oflow;
    
    datapath dut (clk100Mhz, rst, add_en, load15, dec_en, btn_pulse, count, zero, oflow);
    
    always #5 clk100Mhz = ~clk100Mhz;
    
    task add (input[3:0] b); begin add_en = 1; btn_pulse = b; #10 add_en = 0; #10; end endtask
    task dec;                begin dec_en = 1;                #10 dec_en = 0; #10; end endtask
    task ld15;               begin load15 = 1;                #10 load15 = 0; #10; end endtask
    
    initial begin
        $monitor("count = %0d oflow = %b", count, oflow);
        #20 rst = 0;
        add(4'b1000); 
        dec;
        add(4'b0100);
        add(4'b0010);
        add(4'b0001);
        add(4'b1000);
        add(4'b1000);
        dec;
        ld15;
        #20 $finish;
     end
endmodule
