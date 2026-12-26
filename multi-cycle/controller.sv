typedef enum logic [2:0] STATE {
    FETCH,
    DECODE,
    MEM_ADR,
    MEM_READ,
    MEM_WB,
    MEM_WRITE
} state_t;

enum logic [6:0] OP {
    LW = 7'b0000011,
    SW = 7'b0100011
};

module controller (
    input logic clk,
    input logic [6:0] op,
    input logic [2:0] funct3,
    input logic funct7,
    input logic zero,
    output logic pc_write,
    output logic adr_src,
    output logic mem_write,
    output logic ir_write,
    output logic [1:0] result_src,
    output logic [2:0] alu_ctr,
    output logic [1:0] alu_src_a,
    output logic [1:0] alu_src_b,
    output logic [1:0] imm_src,
    output logic reg_write
);
    // FSM decoder
    state_t state, next_state;
    always_ff @(posedge clk) begin
        state <= next_state;
    end

    logic [1:0] alu_op;
    logic pc_update, branch;
    always_comb begin
        next_state = state;
        if (state == FETCH) begin
            adr_src = 0;
            ir_write = 1;
            alu_src_a = 2'b00;
            alu_src_b = 2'b10;
            alu_op = 2'b00;
            result_src = 2'b10;
            pc_update = 1;
            next_state = DECODE;
        end else if (state == DECODE) begin
            if (op == LW || op == SW) begin
                next_state = MEM_ADR;
            end
        end else if (state == MEM_ADR) begin
            alu_src_a = 2'b10;
            alu_src_b = 2'b01;
            alu_op = 2'b00;
            if (op == LW) begin
                next_state = MEM_READ;
            end else if (op == SW) begin
                next_state = MEM_WRITE;
            end
        end else if (state == MEM_READ) begin
            result_src = 2'b00;
            adr_src = 1;
            next_state = MEM_WB;
        end else if (state == MEM_WB) begin
            result_src = 2'b01;
            reg_write = 1;
            next_state = FETCH;
        end else if (state == MEM_WRITE) begin
            alu_op = 2'b00;
            adr_src = 1;
            mem_write = 1;
            state = FETCH;
        end
    end

    assign pc_write = pc_update || (branch && zero);

    // ALU decoder
    always_comb begin
        case (alu_op)
            2'b00: alu_ctr = 3'b000;
            default: alu_ctr = 3'bxxx;
        endcase
    end

    // Instruction decoder
    always_comb begin
        case (op)
            // I-type
            7'b0010011, 7'b0000011, 7'b1100111, 7'b0001111, 7'b1110011: imm_src = 2'b00;
            // S-type
            7'b0100011: imm_src = 2'b01;
            // B-type
            7'b1100011: imm_src = 2'b10;
            // J-type
            7'b1101111: imm_src = 2'b11;
        endcase
    end
endmodule