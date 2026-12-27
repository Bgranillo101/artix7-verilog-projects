`timescale 1ns / 1ps

// 2-FF synchronizer + N-bit saturating stability counter debouncer (active-high reset)
module debouncer #(parameter N = 20) (
    input  wire clk,
    input  wire rst,
    input  wire i_sig,
    output wire o_sig_debounced
);

    (* ASYNC_REG = "TRUE" *) reg isig_rg, isig_sync_rg;
    reg         sig_rg, sig_d_rg, sig_debounced_rg;
    reg [N-1:0] counter_rg;

    localparam [N-1:0] CNT_INIT = {{(N-1){1'b0}}, 1'b1};

    always @(posedge clk) begin
        if (rst) begin
            sig_rg           <= 1'b0;
            sig_d_rg         <= 1'b0;
            sig_debounced_rg <= 1'b0;
            counter_rg       <= CNT_INIT;
        end else begin
            sig_rg   <= isig_sync_rg;
            sig_d_rg <= sig_rg;

            if (sig_d_rg != sig_rg) begin
                counter_rg <= CNT_INIT;
            end else if (!counter_rg[N-1]) begin
                counter_rg <= counter_rg + CNT_INIT;
            end else begin
                sig_debounced_rg <= sig_d_rg;
            end
        end
    end

    always @(posedge clk) begin
        if (rst) begin
            isig_rg      <= 1'b0;
            isig_sync_rg <= 1'b0;
        end else begin
            isig_rg      <= i_sig;
            isig_sync_rg <= isig_rg;
        end
    end

    assign o_sig_debounced = sig_debounced_rg;

endmodule
