`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/19/2026 12:01:40 PM
// Design Name: 
// Module Name: input_module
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


module input_module #(parameter DB = 20)(
    input clk100Mhz,
    input rst,
    input sw,
    input [3:0] btn,
    output [3:0] btn_pulse,
    output sw_pulse
    );
    
    wire [4:0] db;
    reg [4:0] prev;
    
    debouncer #(DB) d0 (.clk(clk100Mhz), .rst(rst), .i_sig(btn[0]), .o_sig_debounced(db[0]));
    debouncer #(DB) d1 (.clk(clk100Mhz), .rst(rst), .i_sig(btn[1]), .o_sig_debounced(db[1]));
    debouncer #(DB) d2 (.clk(clk100Mhz), .rst(rst), .i_sig(btn[2]), .o_sig_debounced(db[2]));
    debouncer #(DB) d3 (.clk(clk100Mhz), .rst(rst), .i_sig(btn[3]), .o_sig_debounced(db[3]));
    debouncer #(DB) d5 (.clk(clk100Mhz), .rst(rst), .i_sig(sw),     .o_sig_debounced(db[4]));

    always @(posedge clk100Mhz)
        if (rst) prev <= 5'b0;
        else prev <= db;
        
    assign {sw_pulse, btn_pulse} = db & ~prev;
endmodule
