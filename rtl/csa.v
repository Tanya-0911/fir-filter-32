
module csa (
    input  wire [39:0] A,
    input  wire [39:0] B,
    input  wire [39:0] C,

    output wire [39:0] Sum,
    output wire [39:0] Carry
);

    // Sum without carry propagation
    assign Sum = A ^ B ^ C;

    // Generate carry bits and shift left by one
    assign Carry = ((A & B) |
                    (B & C) |
                    (A & C)) << 1;

endmodule
