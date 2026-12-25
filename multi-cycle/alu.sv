module alu (
    input logic [2:0] ctr,
    input logic [31:0] src_a,
    input logic [31:0] src_b,
    output logic [31:0] r,
    output logic zero
);
    always_comb begin
        case (ctr)
            3'b000: r = src_a + src_b;
            3'b001: r = src_a - src_b;
        endcase
    end
    assign zero = (r == 32'b0);
endmodule