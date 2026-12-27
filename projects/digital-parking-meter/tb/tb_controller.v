`timescale 1ns / 1ps

module tb_controller;

    reg        clk = 0;
    reg        rst = 1;
    reg        sw_pulse = 0;
    reg  [3:0] btn_pulse = 4'b0;
    wire       add_en, load15, dec_en, blank, zero, oflow;
    wire [9:0] count;

    integer errors = 0;

    controller #(4) ctrl (
        .clk(clk), .rst(rst), .sw_pulse(sw_pulse), .zero(zero), .btn_pulse(btn_pulse),
        .add_en(add_en), .load15(load15), .dec_en(dec_en), .blank(blank)
    );

    datapath #(0) dp (
        .clk(clk), .rst(rst), .add_en(add_en), .load15(load15), .dec_en(dec_en),
        .btn_pulse(btn_pulse), .count(count), .zero(zero), .oflow(oflow)
    );

    always #5 clk = ~clk;

    task check_eq(input integer got, input integer exp, input [8*32-1:0] label);
        begin
            if (got !== exp) begin
                $display("FAIL [%0s] t=%0t: got=%0d expected=%0d", label, $time, got, exp);
                errors = errors + 1;
            end
        end
    endtask

`ifdef DUMP_VCD
    initial begin
        $dumpfile("tb_controller.vcd");
        $dumpvars(0, tb_controller);
    end
`endif

    initial begin
        @(negedge clk);
        @(negedge clk);
        rst = 0;
        @(posedge clk); #1;
        check_eq(count, 0, "reset_count");
        check_eq(blank, 0, "blank_low_first_half");

        // In EXPIRED, cnt>=2 asserts blank
        repeat (2) @(posedge clk); #1;
        check_eq(blank, 1, "blank_high_second_half");

        // Add 30 via btn_pulse[0] -> enters RUN, blank must be 0
        @(negedge clk); btn_pulse = 4'b0001;
        @(negedge clk); btn_pulse = 4'b0000;
        #1;
        check_eq(count, 30, "count_after_add30");
        check_eq(blank, 0, "blank_off_in_run");

        // Simultaneous add + sw_pulse: add_en has priority over load15
        @(negedge clk); btn_pulse = 4'b0001; sw_pulse = 1;
        @(negedge clk); btn_pulse = 4'b0000; sw_pulse = 0;
        #1;
        check_eq(count, 60, "add_priority_over_load15");

        // Load 15 via sw_pulse
        @(negedge clk); sw_pulse = 1;
        @(negedge clk); sw_pulse = 0;
        #1;
        check_eq(count, 15, "count_after_load15");

        // Wait 16 ticks (16 * 4 = 64 clocks) -> returns to 0 and EXPIRED
        repeat (64) @(posedge clk);
        #1;
        check_eq(count, 0, "count_at_zero");

        if (errors == 0)
            $display("PASS: tb_controller (FSM, blanking, priority & countdown verified)");
        else
            $fatal(1, "tb_controller failed (%0d errors)", errors);
        $finish;
    end

    initial begin
        #200_000;
        $fatal(1, "tb_controller TIMEOUT");
    end

endmodule
