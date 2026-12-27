`timescale 1ns / 1ps
module tb_signed_multiplier;
    parameter EXHAUSTIVE = 0;
    parameter NRANDOM    = 200;

    reg         clk = 0, reset = 1, start = 0;
    reg  [7:0]  A = 0, B = 0;
    wire [15:0] P;
    wire        busy, done_flag;

    signed_multiplier dut (.clk(clk), .reset(reset), .start(start), .A(A), .B(B),
                           .P(P), .busy(busy), .done_flag(done_flag));

    always #5 clk = ~clk;

    wire [1:0]  state = dut.u_ctrl.state;
    wire        done  = dut.u_ctrl.done;
    wire        step  = dut.u_ctrl.step;
    wire [15:0] M     = dut.u_dp.M;
    wire [7:0]  Q     = dut.u_dp.Q;
    wire [15:0] ACC   = dut.u_dp.ACC;
    wire [2:0]  count = dut.u_dp.count;
    wire        neg   = dut.u_dp.neg;

    integer tests = 0, arith_err = 0, proto_err = 0, timeout_err = 0;
    integer i, j, k, cyc, steps;
    integer sa, sb, refp;
    reg [15:0] prevP;
    reg trace = 0;
    reg [7:0] set [0:6];

    task mult(input [7:0] a, input [7:0] b);
        begin
            @(negedge clk);
            A = a; B = b; start = 1;
            prevP = P;
            @(posedge clk); #1;
            start = 0;
            if (busy !== 1 || done_flag !== 0) begin
                proto_err = proto_err + 1;
                $display("PROTO FAIL: after E0 busy=%b done_flag=%b", busy, done_flag);
            end
            cyc = 0; steps = 0;
            while (done_flag !== 1 && cyc < 30) begin
                if (step) steps = steps + 1;
                @(posedge clk); #1;
                cyc = cyc + 1;
                if (done_flag !== 1) begin
                    if (busy !== 1) begin proto_err = proto_err + 1;
                        $display("PROTO FAIL: busy low at E%0d", cyc); end
                    if (P !== prevP) begin proto_err = proto_err + 1;
                        $display("PROTO FAIL: P changed early at E%0d", cyc); end
                end
            end
            tests = tests + 1;
            if (cyc >= 30) begin
                timeout_err = timeout_err + 1;
                $display("TIMEOUT FAIL: no done_flag for %0d x %0d", $signed(a), $signed(b));
            end
            else begin
                if (cyc !== 9) begin proto_err = proto_err + 1;
                    $display("PROTO FAIL: latency %0d (expected 9)", cyc); end
                if (steps !== 8) begin proto_err = proto_err + 1;
                    $display("PROTO FAIL: %0d iteration edges (expected 8)", steps); end
                if (busy !== 0) begin proto_err = proto_err + 1;
                    $display("PROTO FAIL: busy still high at E9"); end
            end
            sa = $signed(a); sb = $signed(b); refp = sa * sb;
            if (P !== refp[15:0]) begin
                arith_err = arith_err + 1;
                $display("ARITH FAIL: %0d x %0d -> P=%0d (%h), expected %0d (%h)",
                         sa, sb, $signed(P), P, refp, refp[15:0]);
            end
        end
    endtask

    task directed(input [7:0] a, input [7:0] b);
        begin
            mult(a, b);
            $display("  %5d x %5d = %6d  (P = %h)", $signed(a), $signed(b), $signed(P), P);
        end
    endtask

    integer e = -1;
    reg     was_load;
    initial $timeformat(-9, 0, " ns", 7);
    always @(posedge clk) if (trace) begin
        was_load = dut.u_ctrl.load;
        e = was_load ? 0 : (e < 0 ? -1 : e + 1);
        if (e >= 0) begin
            #2 $write("  E%0d %t  st=%0d  M=%h  Q=%b  ACC=%h  count=%0d",
                      e, $time, state, M, Q, ACC, count);
            $display("  neg=%b  busy=%b  done=%b  done_flag=%b  P=%h",
                     neg, busy, done, done_flag, P);
        end
    end

    initial begin
        set[0] = -128; set[1] = -127; set[2] = -1; set[3] = 0;
        set[4] = 1;    set[5] = 2;    set[6] = 127;

        repeat (2) @(negedge clk);
        reset = 0;

        $display("--- Trace: A = -13, B = 7 (state 0=IDLE 1=ITER 2=DONE) ---");
        trace = 1;
        directed(-13, 7);
        @(posedge clk); #3 trace = 0;

        $display("--- Directed corner-case checks ---");
        directed(0, 0);       directed(0, -128);   directed(1, -128);
        directed(-1, -128);   directed(13, 7);     directed(-13, 7);
        directed(13, -7);     directed(-13, -7);   directed(127, 127);
        directed(-128, 127);  directed(-128, -128);

        $display("--- Last-iteration case: 3 x -128 (|B| = 1000_0000) ---");
        directed(3, -128);

        $display("--- Set pairs (49) ---");
        for (i = 0; i < 7; i = i + 1)
            for (j = 0; j < 7; j = j + 1)
                mult(set[i], set[j]);

        $display("--- %0d random pairs ---", NRANDOM);
        for (k = 0; k < NRANDOM; k = k + 1)
            mult($random, $random);

        if (EXHAUSTIVE) begin
            $display("--- Exhaustive 65,536 pairs ---");
            for (i = 0; i < 256; i = i + 1)
                for (j = 0; j < 256; j = j + 1)
                    mult(i, j);
        end

        $display("--- Protocol: done_flag stays high ---");
        repeat (5) @(posedge clk); #1;
        if (done_flag !== 1 || busy !== 0) begin proto_err = proto_err + 1;
            $display("PROTO FAIL: done_flag not sticky"); end

        $display("--- Protocol: operands change + start pulses while busy ---");
        mult_with_interference;

        $display("--- Protocol: reset during operation, then recovery ---");
        @(negedge clk); A = 127; B = 127; start = 1;
        @(negedge clk); start = 0;
        repeat (3) @(negedge clk);
        reset = 1;
        @(posedge clk); #1;
        if (busy !== 0 || done_flag !== 0 || P !== 0 || state !== 0) begin
            proto_err = proto_err + 1;
            $display("PROTO FAIL: reset did not clear (busy=%b flag=%b P=%h st=%0d)",
                     busy, done_flag, P, state); end
        @(negedge clk); reset = 0;
        repeat (12) @(posedge clk); #1;
        if (done_flag !== 0 || P !== 0) begin proto_err = proto_err + 1;
            $display("PROTO FAIL: stale result after reset"); end
        directed(-13, 7);
        directed(13, -7);

        $display("--- Protocol: reset after completion ---");
        @(negedge clk); reset = 1;
        @(posedge clk); #1;
        if (P !== 0 || done_flag !== 0 || busy !== 0) begin proto_err = proto_err + 1;
            $display("PROTO FAIL: reset after completion did not clear"); end
        @(negedge clk); reset = 0;
        directed(-1, -128);

        $display("==================================================");
        $display(" Operations checked : %0d", tests);
        $display(" Arithmetic errors  : %0d", arith_err);
        $display(" Protocol errors    : %0d", proto_err);
        $display(" Timeout errors     : %0d", timeout_err);
        if (arith_err == 0 && proto_err == 0 && timeout_err == 0) begin
            $display(" RESULT: PASS");
        end else begin
            $display(" RESULT: FAIL");
            $fatal(1, "tb_signed_multiplier failed");
        end
        $display("==================================================");
        $finish;
    end

`ifdef DUMP_VCD
    initial begin
        $dumpfile("tb_signed_multiplier.vcd");
        $dumpvars(0, tb_signed_multiplier);
    end
`endif

    task mult_with_interference;
        integer w;
        begin
            @(negedge clk); A = 13; B = 7; start = 1;
            @(negedge clk); start = 0;
            repeat (2) @(negedge clk);
            A = 100; B = -50; start = 1;
            @(negedge clk); start = 0;
            w = 0;
            while (state !== 2) begin
                @(negedge clk);
                w = w + 1;
                if (w > 30) $fatal(1, "mult_with_interference TIMEOUT");
            end
            start = 1;
            @(posedge clk); #1;
            @(negedge clk); start = 0;
            tests = tests + 1;
            if (P !== 16'd91) begin arith_err = arith_err + 1;
                $display("ARITH FAIL: interference case P=%0d, expected 91", $signed(P)); end
            repeat (4) @(posedge clk); #1;
            if (busy !== 0 || done_flag !== 1) begin proto_err = proto_err + 1;
                $display("PROTO FAIL: start while busy was queued (busy=%b)", busy); end
            $display("  13 x 7 with interference = %0d (P = %h)", $signed(P), P);
        end
    endtask

    initial begin
        #50_000_000;
        $display("GLOBAL TIMEOUT: RESULT: FAIL");
        $fatal(1, "tb_signed_multiplier GLOBAL TIMEOUT");
    end
endmodule
