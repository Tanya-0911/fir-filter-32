
`timescale 1ns/1ps

module tb_booth_mult;

    reg signed [15:0] A, B;
    wire signed [39:0] P;

    reg signed [31:0] expected_32;
    reg signed [39:0] expected_P;

    integer i;

    booth_mul_csa dut (
        .A(A),
        .B(B),
        .P(P)
    );

    task check_case;
        input signed [15:0] test_A;
        input signed [15:0] test_B;

        begin
            A = test_A;
            B = test_B;

            expected_32 = test_A * test_B;
            expected_P = {{8{expected_32[31]}}, expected_32};

            #1;

            if (P !== expected_P) begin
                $display("FAIL");
                $display("A        = %0d", A);
                $display("B        = %0d", B);
                $display("Actual   = %h", P);
                $display("Expected = %h", expected_P);
                $fatal(1);
            end
            else begin
                $display("PASS: A=%0d B=%0d Product=%0d",
                         A, B, P);
            end
        end
    endtask

    initial begin

        $dumpfile("sim/booth.vcd");
        $dumpvars(0, tb_booth_mult);

        // Directed tests from the report.
        check_case(25, 4);
        check_case(-12, 7);
        check_case(-15, -3);

        check_case(0, 1234);
        check_case(1, -1);

        check_case(32767, 1);
        check_case(-32768, 1);

        check_case(32767, 32767);
        check_case(-32768, -32768);

        // Random tests.
        for (i = 0; i < 100; i = i + 1) begin
            check_case($urandom, $urandom);
        end

        $display("--------------------------------");
        $display("ALL BOOTH MULTIPLIER TESTS PASSED");
        $display("--------------------------------");

        $finish;

    end

endmodule

