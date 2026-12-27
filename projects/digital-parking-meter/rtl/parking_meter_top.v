`timescale 1ns / 1ps

// Top-level digital parking meter for Digilent Nexys A7-100T
module parking_meter_top #(
    parameter ONE_SEC = 100_000_000,
    parameter REFRESH = 100_000,
    parameter DB      = 20,
    parameter USE_CLA = 0
)(
    input        clk100Mhz,
    input        rst,
    input        sw,
    input  [3:0] btn,
    output       OFLOW,
    output       DP,
    output [7:0] anode,
    output [7:1] cathode
);

    // Synchronize mechanical slide-switch reset to prevent recovery/removal glitches
    (* ASYNC_REG = "TRUE" *) reg rst_meta = 1'b1, rst_sync = 1'b1;
    always @(posedge clk100Mhz) begin
        rst_meta <= rst;
        rst_sync <= rst_meta;
    end

    wire [3:0]  btn_pulse;
    wire        sw_pulse, add_en, load15, dec_en, zero, blank;
    wire [9:0]  count;
    wire [11:0] bcd;

    input_module #(DB)     u_in   (.clk(clk100Mhz), .rst(rst_sync), .sw(sw), .btn(btn), .btn_pulse(btn_pulse), .sw_pulse(sw_pulse));
    controller   #(ONE_SEC) u_ctrl (.clk(clk100Mhz), .rst(rst_sync), .sw_pulse(sw_pulse), .zero(zero), .btn_pulse(btn_pulse), .add_en(add_en), .load15(load15), .dec_en(dec_en), .blank(blank));
    datapath     #(USE_CLA) u_dp   (.clk(clk100Mhz), .rst(rst_sync), .add_en(add_en), .load15(load15), .dec_en(dec_en), .btn_pulse(btn_pulse), .count(count), .zero(zero), .oflow(OFLOW));
    bin2bcd                 u_bcd  (.clk(clk100Mhz), .rst(rst_sync), .bin(count), .bcd(bcd));
    sevenseg     #(REFRESH) u_seg  (.clk(clk100Mhz), .rst(rst_sync), .bcd(bcd), .blank(blank), .anode(anode), .cathode(cathode), .DP(DP));

endmodule
