
module black_cell (
    input  wire Gk,
    input  wire Pk,
    input  wire Gj,
    input  wire Pj,
    output wire Gout,
    output wire Pout
);

    assign Gout = Gk | (Pk & Gj);
    assign Pout = Pk & Pj;

endmodule


module gray_cell (
    input  wire Gk,
    input  wire Pk,
    input  wire Gj,
    output wire Gout
);

    assign Gout = Gk | (Pk & Gj);

endmodule

