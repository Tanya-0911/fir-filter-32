
module booth_mul_csa (
    input  wire signed [15:0] A,
    input  wire signed [15:0] B,
    output wire signed [39:0] P
);

    // Sign-extend A to 40 bits before shifting.
    wire signed [39:0] A_ext = {{24{A[15]}}, A};

    // Append zero to the multiplier for Booth recoding.
    wire signed [17:0] B_ext = {B[15], B, 1'b0};

    // Eight 40-bit partial products.
    reg signed [39:0] pp [0:7];

    integer i;

    // Radix-4 Booth partial-product generation.
    always @(*) begin
        for (i = 0; i < 8; i = i + 1) begin
            case (B_ext[2*i +: 3])

                3'b000, 3'b111:
                    pp[i] = 40'sd0;

                3'b001, 3'b010:
                    pp[i] = A_ext <<< (2*i);

                3'b011:
                    pp[i] = A_ext <<< (2*i + 1);

                3'b100:
                    pp[i] = -(A_ext <<< (2*i + 1));

                3'b101, 3'b110:
                    pp[i] = -(A_ext <<< (2*i));

                default:
                    pp[i] = 40'sd0;

            endcase
        end
    end

    // CSA reduction tree.
    wire [39:0] s1, c1, s2, c2;
    wire [39:0] s3, c3, s4, c4;
    wire [39:0] s5, c5, s6, c6;

    // Stage 1: 8 partial products -> 6 vectors
    csa csa1(pp[0], pp[1], pp[2], s1, c1);
    csa csa2(pp[3], pp[4], pp[5], s2, c2);

    // Stage 2: 6 vectors -> 4 vectors
    csa csa3(s1, c1, s2, s3, c3);
    csa csa4(c2, pp[6], pp[7], s4, c4);

    // Stage 3: 4 vectors -> 3 vectors
    csa csa5(s3, c3, s4, s5, c5);

    // Stage 4: 3 vectors -> 2 vectors
    csa csa6(s5, c5, c4, s6, c6);

    // Temporary final addition for functional verification.
 
    // Final carry-propagate addition using Han-Carlson adder
wire [39:0] final_sum;
wire final_cout;

han_carlson_40 final_adder (
    .A(s6),
    .B(c6),
    .Cin(1'b0),
    .Sum(final_sum),
    .Cout(final_cout)
);

assign P = final_sum;

endmodule
