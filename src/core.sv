module core (
    input logic clk
);
    // Program counter
    logic [31:0] pc = 'd1000;
    logic [31:0] pc_next;
    always_ff @(posedge clk) begin
        pc <= pc_next;
    end

    assign pc_next = pc + 4;

    // Instruction RAM
    logic [31:0] instr;
    iram iram(
        .a(pc),
        .rd(instr)
    );

    // Registers
    logic we3;
    logic [4:0] a1;
    logic [4:0] a2;
    logic [4:0] a3;
    logic [31:0] wd3;
    logic [31:0] rd1;
    logic [31:0] rd2;
    regfile regfile(
        .clk(clk),
        .we3(we3),
        .a1(a1),
        .a2(a2),
        .a3(a3),
        .wd3(wd3),
        .rd1(rd1),
        .rd2(rd2)
    );

    logic [31:0] dram_data;
    logic [31:0] dram_a;
    logic [31:0] dram_wd;
    logic we;

    dram dram(
        .clk(clk),
        .a(dram_a),
        .we(we),
        .wd(dram_wd),
        .rd(dram_data)
    );
    /* verilator lint_off LATCH *//* verilator lint_off LATCH */
    always_comb begin
        if (instr[6:0] == 'b11) begin
            a1 = instr[19:15];
            dram_a = {{20{instr[31]}}, instr[31:20]} + rd1;
            a3 = instr[11:7];
            we3 = 1;
            wd3 = dram_data;
        end else if (instr[6:0] == 7'b0100011) begin
            a1 = instr[19:15];
            a2 = instr[24:20];
            dram_a = {{20{instr[31]}}, instr[31:25], instr[11:7]} + rd1;
            dram_wd = rd2;
            we = 1;
        end
    end
endmodule