`timescale 1ns / 1ps

module multiplier_board_top #(parameter DB = 20) (
    input CLK100MHZ, 
    input [15:0] SW, 
    input BTNC,            // start
    input BTNU,            // synchronous reset
    output [15:0] LED,
    output LED16_R,        //busy
    output LED16_G,        //done
    output LED16_B        //unused
);

reg [3:0] por_sr = 4'b1111;
always @(posedge CLK100MHZ) por_sr <= {por_sr[2:0], 1'b0};
wire por = por_sr[3];

wire btnc_db, btnu_db;
debouncer #(DB) db_start (.clk(CLK100MHZ), .rst(por), .i_sig(BTNC), .o_sig_debounced(btnc_db));
debouncer #(DB) db_reset (.clk(CLK100MHZ), .rst(por), .i_sig(BTNU), .o_sig_debounced(btnu_db));

reg btnc_prev = 1'b0;
always @(posedge CLK100MHZ) btnc_prev <= btnc_db;
wire start_pulse = btnc_db & ~btnc_prev;

wire core_reset = btnu_db | por;

(* ASYNC_REG = "TRUE" *) reg [15:0] sw_meta = 16'd0, sw_sync = 16'd0;
always @(posedge CLK100MHZ) begin
    sw_meta <= SW;
    sw_sync <= sw_meta;
end

wire [15:0] P;
wire busy, done_flag;
signed_multiplier core (.clk(CLK100MHZ), .reset(core_reset), .start(start_pulse), .A(sw_sync[15:8]),
.B(sw_sync[7:0]), .P(P), .busy(busy), .done_flag(done_flag));

assign LED = P;
assign LED16_G = done_flag;
assign LED16_R = busy;
assign LED16_B = 1'b0;

endmodule

