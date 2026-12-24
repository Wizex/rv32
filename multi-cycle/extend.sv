module extend (
    input logic [11:0] imm,
    input logic [1:0] imm_src,
    output logic [31:0] imm_ext
);
    assign imm_ext = {20{imm[11]}, imm};
endmodule