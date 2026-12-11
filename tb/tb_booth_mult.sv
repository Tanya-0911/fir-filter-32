
`timescale 1ns/1ps

module tb_booth_mult;

    reg signed [16:0] A;
    reg signed [15:0] B;
    wire signed [39:0] P;

    reg signed [63:0] expected_wide;
    reg signed [39:0] expected_P;

    integer i;

    booth_mul_csa dut (
        .A(A),
        .B(B),
        .P(P)
    );

    task check_case;
        input signed [16:0] test_A;
        input signed [15:0] test_B;

        begin
            A = test_A;
            B = test_B;

            expected_wide =
                {{47{test_A[16]}}, test_A} *
                {{48{test_B[15]}}, test_B};

            expected_P = expected_wide[39:0];

            #1;

            if (P !== expected_P) begin
                $display("FAIL");
                $display("A        = %0d", A);
                $display("B        = %0d", B);
                $display("Actual   = %h", P);
                $display("Expected = %h", expected_P);
                $fatal(1);
            end
        end
    endtask

    initial begin

        $dumpfile("sim/booth.vcd");
        $dumpvars(0, tb_booth_mult);

        // Directed tests
        check_case(17'sd0, 16'sd1234);
        check_case(17'sd1, -16'sd1);
        check_case(17'sd65534, 16'sd2);
        check_case(-17'sd65536, 16'sd2);
        check_case(17'sd131070, 16'sd32767);
        check_case(-17'sd65536, -16'sd32768);

        // Boundary tests
        check_case(17'sd65535, 16'sd1);
        check_case(-17'sd65536, 16'sd1);

        // Random tests
        for (i = 0; i < 500; i = i + 1) begin
            check_case($urandom, $urandom);
        end

        $display("--------------------------------");
        $display("ALL 17x16 BOOTH TESTS PASSED");
        $display("--------------------------------");

        $finish;

    end

endmodule

