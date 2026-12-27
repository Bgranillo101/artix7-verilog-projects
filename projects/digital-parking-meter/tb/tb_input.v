`timescale 1ns / 1ps

module tb_input;

    reg        clk100Mhz = 0;
    reg        rst = 1;
    reg        sw = 0;
    reg  [3:0] btn = 4'b0;
    wire [3:0] btn_pulse;
    wire       sw_pulse;

    integer btn0_pulses = 0;
    integer btn3_pulses = 0;
    integer sw_pulses   = 0;
    integer errors      = 0;

    input_module #(4) dut (
        .clk100Mhz(clk100Mhz),
        .rst(rst),
        .sw(sw),
        .btn(btn),
        .btn_pulse(btn_pulse),
        .sw_pulse(sw_pulse)
    );

    always #5 clk100Mhz = ~clk100Mhz;

    always @(posedge clk100Mhz) begin
        if (!rst) begin
            if (btn_pulse[0]) btn0_pulses = btn0_pulses + 1;
            if (btn_pulse[3]) btn3_pulses = btn3_pulses + 1;
            if (sw_pulse)     sw_pulses   = sw_pulses + 1;
        end
    end

    initial begin
        #20 rst = 0;

        // Short bounce on btn[0] (20ns) must not produce a pulse
        #50 btn[0] = 1;
        #20 btn[0] = 0;
        #20 btn[0] = 1;
        #20 btn[0] = 0;
        #20;
        if (btn0_pulses !== 0) begin
            $display("FAIL: bounce triggered btn0_pulse");
            errors = errors + 1;
        end

        // Sustained press on btn[0] -> exactly 1 pulse
        btn[0] = 1;
        #150 btn[0] = 0;
        if (btn0_pulses !== 1) begin
            $display("FAIL: expected 1 btn0_pulse, got %0d", btn0_pulses);
            errors = errors + 1;
        end

        // Sustained press on btn[3] -> exactly 1 pulse
        #100 btn[3] = 1;
        #150 btn[3] = 0;
        if (btn3_pulses !== 1) begin
            $display("FAIL: expected 1 btn3_pulse, got %0d", btn3_pulses);
            errors = errors + 1;
        end

        // Sustained switch flip -> exactly 1 pulse
        #100 sw = 1;
        #200;
        if (sw_pulses !== 1) begin
            $display("FAIL: expected 1 sw_pulse, got %0d", sw_pulses);
            errors = errors + 1;
        end

        if (errors == 0)
            $display("PASS: tb_input (debounce rejection + 3 single-cycle pulses verified)");
        else begin
            $display("FAIL: tb_input (%0d errors)", errors);
            $fatal(1);
        end
        $finish;
    end

endmodule
