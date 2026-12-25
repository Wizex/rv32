module core (
    input logic clk
);
    logic [31:0] result;

    // PC
    logic pc_write;
    logic [31:0] pc;
    logic [31:0] pc_next;
    logic en;
    assign en = pc_write;

    always_ff @(posedge clk) begin
        if (en) begin
            pc <= pc_next;
        end
    end
    assign pc_next = result;

    // RAM
    logic [31:0] adr, alu_out;
    logic we;
    logic [31:0] wd, ram_rd;
    logic adr_src;
    assign adr = adr_src == 0 ? pc : alu_out;
    logic mem_write;
    assign we = mem_write;
    ram ram(
        .clk(clk),
        .we(we),
        .a(adr),
        .wd(wd),
        .rd(ram_rd)
    );

    // Instruction
    logic [31:0] instr, old_pc;
    logic ir_write;
    always_ff @(posedge clk) begin
        if (ir_write) begin
            instr <= ram_rd;
            old_pc <= pc;
        end
    end

    // Data
    logic [31:0] data;
    always_ff @(posedge clk) begin
        data <= ram_rd;
    end

    // Decoding
    logic [6:0] opcode;
    logic [4:0] rd, rs1, rs2;
    logic [31:7] imm;
    logic [2:0] funct3;
    assign opcode = instr[6:0];
    assign rd     = instr[11:7];
    assign rs1    = instr[19:15];
    assign rs2    = instr[24:20];
    assign imm    = instr[31:7];
    assign funct3 = instr[14:12];

    // Registers
    logic we3;
    logic [4:0] a1, a2, a3;
    logic [31:0] wd3, rd1, rd2;

    assign wd3 = result;
    assign a3 = rd;
    assign a1 = rs1;
    assign a2 = rs2;

    regfile regs(
        .clk(clk),
        .we3(we3),
        .a1(a1),
        .a2(a2),
        .a3(a3),
        .wd3(wd3),
        .rd1(rd1),
        .rd2(rd2)
    );

    logic [31:0] write_data;
    always_ff @(posedge clk) begin
        write_data <= rd2;
    end
    assign wd = write_data;

    logic [31:0] a;
    always_ff @(posedge clk) begin
        a <= rd1;
    end

    // Extend
    logic [31:0] imm_ext;
    logic [1:0] imm_src = 2'b00;
    extend ext(
        .imm(imm),
        .imm_src(imm_src),
        .imm_ext(imm_ext)
    );

    // ALU source A
    logic [1:0] alu_src_a_ctr;
    logic [31:0] alu_src_a;
    always_comb begin
        case (alu_src_a_ctr)
            2'b00: alu_src_a = pc;
            2'b01: alu_src_a = old_pc;
            2'b10: alu_src_a = a;
        endcase
    end

    // ALU source B
    logic [1:0] alu_src_b_ctr;
    logic [31:0] alu_src_b;
    always_comb begin
        case (alu_src_b_ctr)
            2'b00: alu_src_b = write_data;
            2'b01: alu_src_b = imm_ext;
            2'b10: alu_src_b = 4;
        endcase
    end

    // ALU
    logic zero;
    logic [31:0] alu_r;
    logic [2:0] alu_ctr = 3'b000;
    alu alu(
        .ctr(alu_ctr),
        .src_a(alu_src_a),
        .src_b(alu_src_b),
        .r(alu_r),
        .zero(zero)
    );

    // ALU out register
    always_ff @(posedge clk) begin
        alu_out <= alu_r; 
    end

    // Result source
    logic [1:0] result_src;
    always_comb begin
        case (result_src)
            2'b00: result = alu_out;
            2'b01: result = data;
            2'b10: result = alu_r;
        endcase
    end

endmodule