`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/26/2026 12:36:16 PM
// Design Name: 
// Module Name: parking_meter_top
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


module parking_meter_top #(parameter ONE_SEC = 100_000_000, REFRESH = 100_000, DB = 20)(
    input clk100Mhz, rst, sw,
    input [3:0] btn,
    output OFLOW, DP,
    output [7:0] anode,
    output [7:1] cathode
    );
    
    wire [3:0] btn_pulse;
    wire sw_pulse, add_en, load15, dec_en, zero, blank;
    wire [9:0] count;
    wire [11:0] bcd;
    
    input_module #(DB) u_in (clk100Mhz, rst, sw, btn, btn_pulse, sw_pulse);
    controller #(ONE_SEC) u_ctrl (clk100Mhz, rst, sw_pulse, zero, btn_pulse, add_en, load15, dec_en, blank);
    datapath u_dp (clk100Mhz, rst, add_en, load15, dec_en, btn_pulse, count, zero, OFLOW);
    bin2bcd u_bcd (clk100Mhz, rst, count, bcd);
    sevenseg #(REFRESH) u_seg (clk100Mhz, rst, bcd, blank, anode, cathode, DP);
endmodule
