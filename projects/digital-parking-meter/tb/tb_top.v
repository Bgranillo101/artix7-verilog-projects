`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/26/2026 12:47:13 PM
// Design Name: 
// Module Name: tb_top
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
module tb_top;
    reg clk100Mhz = 0, rst = 1, sw = 0;
    reg [3:0] btn = 0;
    wire OFLOW, DP;
    wire [7:0] anode;
    wire [7:1] cathode;
    
    parking_meter_top #(2, 2, 3) dut (clk100Mhz, rst, sw, btn, OFLOW, DP, anode, cathode);
    always #5 clk100Mhz = ~clk100Mhz;
    
    task press (input integer i); begin btn[i] = 1; #50 btn[i] = 0; #50; end endtask
    
    initial begin
        #20 rst = 0;
        #40;                    $display("t=%0t start: count = %0d (flashing)", $time, dut.count);
        press(3);               $display("t=%0t BTN3: count = %0d", $time, dut.count);
        press(2);               $display("t=%0t BTN2: count = %0d", $time, dut.count);
        press(3); press(3);     $display("t=%0t 2x BTN3: count = %0d OFLOW = %b", $time, dut.count, OFLOW);
        sw = 1; #120;           $display("t=%0t SW1 up: count = %0d OFLOW = %b", $time, dut.count, OFLOW);
        #360;                   $display("t=%0t later: count = %0d (flashing)", $time, dut.count);
        $finish;
    end
endmodule
