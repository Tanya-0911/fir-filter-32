
`timescale 1ns/1ps

module tb_fir_pair_sum;

    reg signed [15:0] sample_a;
    reg signed [15:0] sample_b;
    wire signed [16:0] pair_sum;

    reg signed [16:0] expected;

    fir_pair_sum dut (
        .sample_a(sample_a),
        .sample_b(sample_b),
        .pair_sum(pair_sum)
    );

    task check_case;
        input signed [15:0] a;
        input signed [15:0] b;
        begin
            sample_a = a;
            sample_b = b;
            expected = a + b;

            #1;

            if (pair_sum !== expected) begin
                $display("FAIL: A=%0d B=%0d", a, b);
                $display("Actual=%0d Expected=%0d",
                         pair_sum, expected);
                $fatal(1);
            end
        end
    endtask

    initial begin
        $dumpfile("sim/fir_pair_sum.vcd");
        $dumpvars(0, tb_fir_pair_sum);

        check_case(100, 200);
        check_case(-100, 50);
        check_case(-100, -200);
        check_case(32767, 32767);
        check_case(-32768, -32768);
        check_case(32767, -32768);
        check_case(0, 0);

        $display("ALL FIR PAIR-SUM TESTS PASSED");
        $finish;
    end

endmodule
