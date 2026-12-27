`timescale 1ns / 1ps

module tb_FourFunctions;

    reg  A, B, C;
    wire O1, O2, O3, O4;

    FourFunctions dut (
        .A(A),
        .B(B),
        .C(C),
        .O1(O1),
        .O2(O2),
        .O3(O3),
        .O4(O4)
    );

    integer i;
    integer errors;
    reg exp_o1, exp_o2, exp_o3, exp_o4;

    initial begin
        errors = 0;
        for (i = 0; i < 8; i = i + 1) begin
            {A, B, C} = i[2:0];
            #10;
            exp_o1 = (A & C) | (~A & B);
            exp_o2 = (A & ~B) | (A & C);
            exp_o3 = ~(A & B) | C;
            exp_o4 = ~B & ~C;

            if ({O1, O2, O3, O4} !== {exp_o1, exp_o2, exp_o3, exp_o4}) begin
                $display("FAIL ABC=%b: got O1..O4=%b%b%b%b, expected %b%b%b%b",
                         {A, B, C}, O1, O2, O3, O4, exp_o1, exp_o2, exp_o3, exp_o4);
                errors = errors + 1;
            end
        end

        if (errors == 0)
            $display("PASS: tb_FourFunctions (8/8 vectors passed)");
        else begin
            $display("FAIL: tb_FourFunctions (%0d errors)", errors);
            $fatal(1);
        end
        $finish;
    end

`ifdef DUMP_VCD
    initial begin
        $dumpfile("tb_FourFunctions.vcd");
        $dumpvars(0, tb_FourFunctions);
    end
`endif

    initial begin
        #10_000;
        $fatal(1, "tb_FourFunctions TIMEOUT");
    end

endmodule
