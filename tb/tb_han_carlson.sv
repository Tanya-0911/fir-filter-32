
`timescale 1ns/1ps

module tb_han_carlson;

    reg  [39:0] A, B;
    reg         Cin;

    wire [39:0] Sum;
    wire        Cout;

    reg [40:0] expected;

    integer i;

    han_carlson_40 dut (
        .A(A),
        .B(B),
        .Cin(Cin),
        .Sum(Sum),
        .Cout(Cout)
    );

    task check_case;
        input [39:0] a_in;
        input [39:0] b_in;
        input        cin_in;

        begin
            A = a_in;
            B = b_in;
            Cin = cin_in;

            expected = {1'b0, a_in}
                     + {1'b0, b_in}
                     + cin_in;

            #1;

            if ({Cout, Sum} !== expected) begin
                $display("FAIL");
                $display("A        = %h", A);
                $display("B        = %h", B);
                $display("Cin      = %b", Cin);
                $display("Sum      = %h", Sum);
                $display("Cout     = %b", Cout);
                $display("Expected = %h", expected);
                $fatal(1);
            end
        end
    endtask

    initial begin

        $dumpfile("sim/han_carlson.vcd");
        $dumpvars(0, tb_han_carlson);

        // Directed tests
        check_case(40'h0000000000, 40'h0000000000, 0);

        check_case(40'h0000000001, 40'h0000000001, 0);

        check_case(40'hFFFFFFFFFF, 40'h0000000001, 0);

        check_case(40'hFFFFFFFFFF, 40'hFFFFFFFFFF, 1);

        check_case(40'hAAAAAAAAAA, 40'h5555555555, 0);

        check_case(40'hFFFFFFFFFF, 40'h0000000000, 1);

        // Random tests
        for (i = 0; i < 500; i = i + 1) begin

            check_case(
                {$urandom, $urandom},
                {$urandom, $urandom},
                $urandom % 2
            );

        end

        $display("--------------------------------");
        $display("ALL HAN-CARLSON TESTS PASSED");
        $display("Directed tests: 6");
        $display("Random tests: 500");
        $display("--------------------------------");

        $finish;

    end

endmodule
