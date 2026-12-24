module core (
    input logic clk
);
    logic [31:0] pc;
    logic [31:0] pc_next;
    logic en;

    always_ff @(posedge clk) begin
        if (en) begin
            pc <= pc_next;
        end
    end
    assign pc_next = pc + 32'd4;

    logic we;
    logic [31:0] wd, rd;
    ram ram(
        .clk(clk),
        .we(we),
        .a(pc),
        .wd(wd),
        .rd(rd)
    );

    logic [31:0] instr;
    logic ir_write;
    always_ff @(posedge clk) begin
        if (ir_write) begin
            instr <= rd;
        end
    end

    logic [6:0] opcode;
    logic [4:0] rd, rs1;
    logic [11:0] imm_i;
    logic [2:0] funct3;
    assign opcode = instr[6:0];
    assign rd     = instr[11:7];
    assign rs1    = instr[19:15];
    assign imm_i  = instr[31:20];
    assign funct3 = instr[14:12];

    logic we3;
    logic [4:0] a1, a2, a3;
    logic [31:0] wd3, rd1, rd2;

    assign a1 = rs1;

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

    logic [31:0] a;
    always_ff @(posedge clk) begin
        a <= rd1;
    end

    logic [31:0] imm_ext;
    extend ext(
        .imm(imm_i),
        .imm_src(0),
        .imm_ext(imm_ext)
    );

endmodule