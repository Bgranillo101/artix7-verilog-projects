`timescale 1ns / 1ps

module tb_input;

    reg        clk = 0;
    reg        rst = 1;
    reg        sw = 0;
    reg  [3:0] btn = 4'b0;
    wire [3:0] btn_pulse;
    wire       sw_pulse;

    integer btn_cnt [0:3];
    integer sw_cnt = 0;
    integer i, k, errors = 0;

    input_module #(4) dut (
        .clk(clk),
        .rst(rst),
        .sw(sw),
        .btn(btn),
        .btn_pulse(btn_pulse),
        .sw_pulse(sw_pulse)
    );

    always #5 clk = ~clk;

    always @(posedge clk) begin
        if (!rst) begin
            for (k = 0; k < 4; k = k + 1)
                if (btn_pulse[k]) btn_cnt[k] = btn_cnt[k] + 1;
            if (sw_pulse) sw_cnt = sw_cnt + 1;
        end
    end

`ifdef DUMP_VCD
    initial begin
        $dumpfile("tb_input.vcd");
        $dumpvars(0, tb_input);
    end
`endif

    initial begin
        for (i = 0; i < 4; i = i + 1) btn_cnt[i] = 0;
        @(negedge clk);
        @(negedge clk);
        rst = 0;

        // Short bounce on btn[0] (20ns) must not trigger any channel
        #50 btn[0] = 1; #20 btn[0] = 0; #20 btn[0] = 1; #20 btn[0] = 0; #40;
        if (btn_cnt[0] + btn_cnt[1] + btn_cnt[2] + btn_cnt[3] + sw_cnt !== 0) begin
            $display("FAIL: bounce triggered spurious pulse");
            errors = errors + 1;
        end

        // Test all 4 buttons with release bounce
        for (i = 0; i < 4; i = i + 1) begin
            btn[i] = 1; #150;
            btn[i] = 0; #10 btn[i] = 1; #10 btn[i] = 0; #120;
            if (btn_cnt[i] !== 1) begin
                $display("FAIL: btn[%0d] expected 1 pulse, got %0d", i, btn_cnt[i]);
                errors = errors + 1;
            end
        end

        // Switch bounce followed by sustained high -> exactly 1 sw_pulse
        sw = 1; #10 sw = 0; #10 sw = 1; #160;
        if (sw_cnt !== 1) begin
            $display("FAIL: sw expected 1 pulse, got %0d", sw_cnt);
            errors = errors + 1;
        end

        if (errors == 0)
            $display("PASS: tb_input (all 4 buttons + sw debounce & release bounce verified)");
        else
            $fatal(1, "tb_input failed (%0d errors)", errors);
        $finish;
    end

    initial begin
        #200_000;
        $fatal(1, "tb_input TIMEOUT");
    end

endmodule
