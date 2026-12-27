`timescale 1ns / 1ps

// 2-FF synchronizer + N-bit stability counter debouncer (active-high reset)
module debouncer #(parameter N = 20) (
    input  clk,
    input  rst,
    input  i_sig,
    output o_sig_debounced
);

    reg         isig_rg, isig_sync_rg;
    reg         sig_rg, sig_d_rg, sig_debounced_rg;
    reg [N-1:0] counter_rg;

    always @(posedge clk) begin
        if (rst) begin
            sig_rg           <= 1'b0;
            sig_d_rg         <= 1'b0;
            sig_debounced_rg <= 1'b0;
            counter_rg       <= {{(N-1){1'b0}}, 1'b1};
        end else begin
            sig_rg     <= isig_sync_rg;
            sig_d_rg   <= sig_rg;
            counter_rg <= (sig_d_rg == sig_rg) ? counter_rg + 1'b1 : {{(N-1){1'b0}}, 1'b1};

            if (counter_rg[N-1])
                sig_debounced_rg <= sig_d_rg;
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
