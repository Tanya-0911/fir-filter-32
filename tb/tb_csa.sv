
`timescale 1ns/1ps

module tb_csa;

    reg  [39:0] A, B, C;
    wire [39:0] Sum, Carry;

    reg [39:0] expected;

    integer i;

    csa dut (
        .A(A),
        .B(B),
        .C(C),
        .Sum(Sum),
        .Carry(Carry)
    );

    task check_case;
        input [39:0] a_in;
        input [39:0] b_in;
        input [39:0] c_in;

        begin
            A = a_in;
            B = b_in;
            C = c_in;

            expected = a_in + b_in + c_in;
            #1;

            if ((Sum + Carry) !== expected) begin
                $display("FAIL");
                $display("A        = %h", A);
                $display("B        = %h", B);
                $display("C        = %h", C);
                $display("Sum      = %h", Sum);
                $display("Carry    = %h", Carry);
                $display("Expected = %h", expected);
                $display("Actual   = %h", Sum + Carry);
                $fatal(1);
            end
        end
    endtask

    initial begin

        $dumpfile("sim/csa.vcd");
        $dumpvars(0, tb_csa);

        // Directed test cases
        check_case(40'd0, 40'd0, 40'd0);

        check_case(40'd1, 40'd1, 40'd1);

        check_case(40'hFFFFFFFFFF,
                   40'd1,
                   40'd0);

        check_case(40'hAAAAAAAAAA,
                   40'h5555555555,
                   40'hFFFFFFFFFF);

        // Random test cases
        for (i = 0; i < 1000; i = i + 1) begin

            check_case(
                {$urandom, $urandom},
                {$urandom, $urandom},
                {$urandom, $urandom}
            );

        end

        $display("--------------------------------");
        $display("ALL CSA TESTS PASSED");
        $display("Directed tests: 4");
        $display("Random tests: 1000");
        $display("--------------------------------");

        $finish;

    end

endmodule
