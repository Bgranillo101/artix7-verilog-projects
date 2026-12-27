`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/26/2026 10:39:32 AM
// Design Name: 
// Module Name: controller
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


module controller #(parameter ONE_SEC = 100_000_000)(
    input clk100Mhz, rst, sw_pulse, zero,
    input [3:0] btn_pulse,
    output add_en, load15, dec_en, blank
    );
    
    localparam EXPIRED = 1'b0, RUN = 1'b1;
    
    reg state;
    reg [26:0] cnt;
    
    wire tick = (cnt == ONE_SEC - 1);
    
    assign add_en = |btn_pulse;
    assign load15 = sw_pulse & ~add_en;
    assign dec_en = (state == RUN) & tick & ~add_en & ~load15;
    assign blank = (state == EXPIRED) & (cnt >= ONE_SEC / 2);
    
    always @(posedge clk100Mhz)
        if (rst) begin
            state <= EXPIRED;
            cnt <= 0;
        end
        else begin
            if (tick || add_en || load15) cnt <= 0;
            else cnt <= cnt + 1;
            case(state)
                EXPIRED: if (add_en || load15) state <= RUN;
                RUN: if (zero && !add_en && !load15) state <= EXPIRED;
            endcase
        end
endmodule
