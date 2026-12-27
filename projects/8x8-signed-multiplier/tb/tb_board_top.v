`timescale 1ns / 1ps
module tb_board_top;
    reg         CLK100MHZ = 0, BTNC = 0, BTNU = 0;
    reg  [15:0] SW = 0;
    wire [15:0] LED;
    wire        LED16_R, LED16_G, LED16_B;

    multiplier_board_top #(.DB(4)) dut (
        .CLK100MHZ(CLK100MHZ), .SW(SW), .BTNC(BTNC), .BTNU(BTNU),
        .LED(LED), .LED16_R(LED16_R), .LED16_G(LED16_G), .LED16_B(LED16_B));

    always #5 CLK100MHZ = ~CLK100MHZ;

    // internal signals to watch
    wire btnc_db     = dut.btnc_db;
    wire start_pulse = dut.start_pulse;
    wire core_reset  = dut.core_reset;
    wire load        = dut.core.u_ctrl.load;

    integer ops = 0, pulses = 0, errors = 0, checks = 0;
    always @(posedge CLK100MHZ) begin
        if (load)        ops    = ops + 1;
        if (start_pulse) pulses = pulses + 1;
    end

    task check(input cond, input [8*48-1:0] msg);
        begin
            checks = checks + 1;
            if (!cond) begin errors = errors + 1; $display("FAIL: %0s", msg); end
            else             $display("ok:   %0s", msg);
        end
    endtask

    task set_btn(input which, input val);
        if (which) BTNU = val; else BTNC = val;
    endtask

    task bouncy_press(input which, input integer hold);
        begin
            set_btn(which,1); #20 set_btn(which,0); #20 set_btn(which,1);
            #20 set_btn(which,0); #20 set_btn(which,1);
            repeat (hold) @(negedge CLK100MHZ);
            set_btn(which,0); #20 set_btn(which,1); #20 set_btn(which,0);
            repeat (30) @(negedge CLK100MHZ);
        end
    endtask

    initial begin
        repeat (20) @(negedge CLK100MHZ);
        check(LED === 16'h0000 && LED16_G === 0 && LED16_R === 0 && LED16_B === 0,
              "power-up: LED=0000, done=0, busy=0");

        bouncy_press(1, 40);
        check(LED === 16'h0000 && LED16_G === 0, "reset: LED=0000, done_flag=0");

        SW = {8'hF3, 8'h07};
        repeat (10) @(negedge CLK100MHZ);
        BTNC = 1; #20 BTNC = 0; #20 BTNC = 1; #20 BTNC = 0; #20 BTNC = 1;
        repeat (100) @(negedge CLK100MHZ);
        check(ops == 1 && pulses == 1, "held Start -> exactly 1 operation");
        check(LED === 16'hFFA5 && LED16_G === 1, "-13 x 7 -> LED=FFA5, done_flag=1");

        SW = {8'h0D, 8'hF9};
        repeat (60) @(negedge CLK100MHZ);
        check(ops == 1 && LED === 16'hFFA5 && LED16_G === 1,
              "switches change while held -> P holds FFA5");
        BTNC = 0; #20 BTNC = 1; #20 BTNC = 0;
        repeat (30) @(negedge CLK100MHZ);
        check(ops == 1, "release -> still 1 operation");

        bouncy_press(0, 40);
        check(ops == 2 && pulses == 2, "second press -> operation #2");
        check(LED === 16'hFFA5 && LED16_G === 1, "13 x -7 -> LED=FFA5");

        SW = {8'h80, 8'h80};
        repeat (10) @(negedge CLK100MHZ);
        bouncy_press(0, 40);
        check(ops == 3 && LED === 16'h4000, "-128 x -128 -> LED=4000");

        SW = {8'hFF, 8'h80};
        repeat (50) @(negedge CLK100MHZ);
        check(ops == 3 && LED === 16'h4000, "switches change, no Start -> LED holds 4000");
        bouncy_press(0, 40);
        check(ops == 4 && LED === 16'h0080, "-1 x -128 -> LED=0080");

        bouncy_press(1, 40);
        check(LED === 16'h0000 && LED16_G === 0 && ops == 4, "reset -> LED=0000, done_flag=0");

        check(saw_busy === 1'b1 && LED16_R === 1'b0, "busy LED16_R asserted and cleared");
        $display("==================================================");
        $display(" Checks: %0d   Errors: %0d   Ops: %0d   Start pulses: %0d",
                 checks, errors, ops, pulses);
        if (errors == 0) begin
            $display(" RESULT: PASS");
        end else begin
            $display(" RESULT: FAIL");
            $fatal(1, "tb_board_top failed");
        end
        $display("==================================================");
        $finish;
    end

    reg prev_sp = 0;
    always @(posedge CLK100MHZ) begin
        if (start_pulse && prev_sp) begin
            errors = errors + 1; $display("FAIL: start_pulse wider than 1 clock");
        end
        prev_sp <= start_pulse;
    end

    // Check busy LED16_R asserts mid-operation and clears on completion
    reg saw_busy = 1'b0;
    always @(posedge CLK100MHZ) if (LED16_R) saw_busy <= 1'b1;

    initial begin
        #200_000;
        $display("TIMEOUT: RESULT: FAIL");
        $fatal(1, "tb_board_top TIMEOUT");
    end

`ifdef DUMP_VCD
    initial begin
        $dumpfile("tb_board_top.vcd");
        $dumpvars(0, tb_board_top);
    end
`endif
endmodule
