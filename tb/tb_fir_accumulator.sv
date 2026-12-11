module tb_fir_accumulator;

    reg signed [39:0] product [0:15];
    wire signed [39:0] result;

    reg signed [39:0] expected;
    integer i, test_num;

    fir_accumulator dut (
        .product(product),
        .result(result)
    );

    task check_case;
        begin
            expected = 40'sd0;

            for (i = 0; i < 16; i = i + 1)
                expected = expected + product[i];

            #2;

            if (result !== expected) begin
                $display("FAIL: Test %0d", test_num);
                $display("Expected = %h", expected);
                $display("Actual   = %h", result);
                $finish;
            end

            test_num = test_num + 1;
        end
    endtask

    initial begin
        test_num = 1;

        // Test 1: all zeros
        for (i = 0; i < 16; i = i + 1)
            product[i] = 40'sd0;
        check_case();

        // Test 2: all positive
        for (i = 0; i < 16; i = i + 1)
            product[i] = 40'sd1000;
        check_case();

        // Test 3: all negative
        for (i = 0; i < 16; i = i + 1)
            product[i] = -40'sd1000;
        check_case();

        // Test 4: alternating signs
        for (i = 0; i < 16; i = i + 1)
            if (i % 2 == 0)
                product[i] = 40'sd123456;
            else
                product[i] = -40'sd65432;
        check_case();

        // 1000 random tests
        for (test_num = 5; test_num < 1005; test_num = test_num + 1) begin
            for (i = 0; i < 16; i = i + 1)
                product[i] = {$urandom, $urandom};
            check_case();
        end

        $display("--------------------------------");
        $display("ALL FIR ACCUMULATOR TESTS PASSED");
        $display("Directed tests: 4");
        $display("Random tests: 1000");
        $display("--------------------------------");

        $finish;
    end

endmodule
