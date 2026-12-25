module extend (
    input logic [31:7] imm,   // instr[31:7], indexed by instruction bit
    input logic [1:0] imm_src,
    output logic [31:0] imm_ext
);
    always_comb begin
        case (imm_src)
            // I-type (12-bit)
            2'b00: imm_ext = {{20{imm[31]}}, imm[31:20]};
            // S-type (12-bit)
            2'b01: imm_ext = {{20{imm[31]}}, imm[31:25], imm[11:7]};
            // B-type (13-bit)
            2'b10: imm_ext = {{20{imm[31]}}, imm[7], imm[30:25], imm[11:8], 1'b0};
            // J-type (21-bit)
            2'b11: imm_ext = {{12{imm[31]}}, imm[19:12], imm[20], imm[30:21], 1'b0};
        endcase
    end
endmodule
