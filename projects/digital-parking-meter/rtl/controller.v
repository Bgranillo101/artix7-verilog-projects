`timescale 1ns / 1ps

// Parking meter FSM controller (EXPIRED / RUN)
module controller #(parameter ONE_SEC = 100_000_000) (
    input        clk,
    input        rst,
    input        sw_pulse,
    input        zero,
    input  [3:0] btn_pulse,
    output       add_en,
    output       load15,
    output       dec_en,
    output       blank
);

    localparam EXPIRED = 1'b0;
    localparam RUN     = 1'b1;
    localparam integer CNT_W = (ONE_SEC > 1) ? $clog2(ONE_SEC) : 1;

    reg             state;
    reg [CNT_W-1:0] cnt;

    wire tick = (cnt == ONE_SEC - 1);

    assign add_en = |btn_pulse;
    assign load15 = sw_pulse & ~add_en;
    assign dec_en = (state == RUN) & tick & ~add_en & ~load15;
    assign blank  = (state == EXPIRED) & (cnt >= (ONE_SEC / 2));

    always @(posedge clk) begin
        if (rst) begin
            state <= EXPIRED;
            cnt   <= {CNT_W{1'b0}};
        end else begin
            if (tick || add_en || load15)
                cnt <= {CNT_W{1'b0}};
            else
                cnt <= cnt + {{(CNT_W-1){1'b0}}, 1'b1};

            case (state)
                EXPIRED: if (add_en || load15)          state <= RUN;
                RUN:     if (zero && !add_en && !load15) state <= EXPIRED;
                default: state <= EXPIRED;
            endcase
        end
    end

endmodule
