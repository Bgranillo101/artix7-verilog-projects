`timescale 1ns / 1ps

module tb_controller;

    reg        clk100Mhz = 0;
    reg        rst = 1;
    reg        sw_pulse = 0;
    reg  [3:0] btn_pulse = 4'b0;
    wire       add_en, load15, dec_en, blank, zero, oflow;
    wire [9:0] count;

    integer errors = 0;

    controller #(4) ctrl (
        .clk100Mhz(clk100Mhz),
        .rst(rst),
        .sw_pulse(sw_pulse),
        .zero(zero),
        .btn_pulse(btn_pulse),
        .add_en(add_en),
        .load15(load15),
        .dec_en(dec_en),
        .blank(blank)
    );

    datapath #(0) dp (
        .clk100Mhz(clk100Mhz),
        .rst(rst),
        .add_en(add_en),
        .load15(load15),
        .dec_en(dec_en),
        .btn_pulse(btn_pulse),
        .count(count),
        .zero(zero),
        .oflow(oflow)
    );

    always #5 clk100Mhz = ~clk100Mhz;

    task check_eq(input integer got, input integer exp, input [8*32-1:0] label);
        begin
            if (got !== exp) begin
                $display("FAIL [%0s] t=%0t: got=%0d expected=%0d", label, $time, got, exp);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        #20 rst = 0;
        check_eq(ctrl.state, 0, "reset_state");
        check_eq(count, 0, "reset_count");

        // Add 30 via btn_pulse[0] -> enters RUN state
        #60 btn_pulse = 4'b0001;
        #10 btn_pulse = 4'b0000;
        #1;
        check_eq(ctrl.state, 1, "run_state_after_add");
        check_eq(count, 30, "count_after_add30");

        // Wait 200 ns (5 ticks of ONE_SEC=4 -> 25)
        #199;
        check_eq(count, 25, "count_after_5_ticks");

        // Load 15 via sw_pulse
        sw_pulse = 1;
        #10 sw_pulse = 0;
        #1;
        check_eq(count, 15, "count_after_load15");

        // Wait for 15 ticks (15 * 40ns = 600ns) + 1 tick to transition to EXPIRED
        #640;
        check_eq(count, 0, "count_at_zero");
        check_eq(ctrl.state, 0, "expired_state_at_zero");

        if (errors == 0)
            $display("PASS: tb_controller (all checks passed)");
        else begin
            $display("FAIL: tb_controller (%0d errors)", errors);
            $fatal(1);
        end
        $finish;
    end

endmodule
