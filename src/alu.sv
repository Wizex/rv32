module alu(
    input logic [2:0] c,
    input logic [31:0] src_a,
    input logic [31:0] src_b,
    output logic z,
    output logic [31:0] r
);
    always_comb begin
        case (c)
            'b000: r = src_a + src_b;
            'b001: r = src_a - src_b;
            'b010: r = src_a & src_b;
            'b011: r = src_a | src_b;
            'b101: r = src_a < src_b;
        endcase
        z = src_a - src_b;
    end
    
endmodule