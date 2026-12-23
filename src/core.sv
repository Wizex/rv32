module core (
    input logic clk
);
    localparam logic [31:0] RESET_PC = 32'd1000;

    typedef enum logic [6:0] {
        OP_LOAD  = 7'b0000011,
        OP_STORE = 7'b0100011,
        OP_RTYPE = 7'b0110011,
        OP_BEQ   = 7'b1100011,
        OP_ADDI  = 7'b0010011,
        OP_JAL   = 7'b1101111
    } opcode_t;

    // Program counter
    logic [31:0] pc = RESET_PC;
    logic [31:0] pc_next;

    always_ff @(posedge clk) pc <= pc_next;

    // Instruction memory
    logic [31:0] instr;
    iram iram (.a(pc), .rd(instr));

    // Instruction fields
    opcode_t     opcode;
    logic [2:0]  funct3;
    logic        funct7_5;
    logic [4:0]  rs1, rs2, rd;
    logic [31:0] imm_i, imm_s, imm_b, imm_j;

    assign opcode   = opcode_t'(instr[6:0]);
    assign funct3   = instr[14:12];
    assign funct7_5 = instr[30];
    assign rs1      = instr[19:15];
    assign rs2      = instr[24:20];
    assign rd       = instr[11:7];
    assign imm_i    = {{20{instr[31]}}, instr[31:20]};
    assign imm_s    = {{20{instr[31]}}, instr[31:25], instr[11:7]};
    assign imm_b    = {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8], 1'b0};
    assign imm_j    = {{12{instr[31]}}, instr[19:12], instr[20], instr[30:21], 1'b0};

    // Register file
    logic        we3;
    logic [4:0]  a1, a2, a3;
    logic [31:0] wd3, rd1, rd2;
    regfile regfile (
        .clk(clk), .we3(we3),
        .a1(a1), .a2(a2), .a3(a3),
        .wd3(wd3), .rd1(rd1), .rd2(rd2)
    );

    // Data memory
    logic        we;
    logic [31:0] dram_a, dram_wd, dram_data;
    dram dram (
        .clk(clk), .a(dram_a), .we(we),
        .wd(dram_wd), .rd(dram_data)
    );

    // Control and datapath
    always_comb begin
        pc_next = pc + 32'd4;
        we3     = 1'b0;
        we      = 1'b0;
        a1      = rs1;
        a2      = rs2;
        a3      = rd;
        wd3     = '0;
        dram_a  = '0;
        dram_wd = '0;

        case (opcode)
            OP_LOAD: begin
                dram_a = imm_i + rd1;
                we3    = 1'b1;
                wd3    = dram_data;
            end

            OP_STORE: begin
                dram_a  = imm_s + rd1;
                dram_wd = rd2;
                we      = 1'b1;
            end

            OP_RTYPE: begin
                we3 = 1'b1;
                case (funct3)
                    3'b000:  wd3 = funct7_5 ? rd1 - rd2 : rd1 + rd2;  // sub / add
                    3'b010:  wd3 = {31'b0, $signed(rd1) < $signed(rd2)}; // slt
                    3'b011:  wd3 = {31'b0, rd1 < rd2};                // sltu
                    3'b110:  wd3 = rd1 | rd2;                         // or
                    3'b111:  wd3 = rd1 & rd2;                         // and
                    default: we3 = 1'b0;                              // not implemented yet
                endcase
            end

            OP_ADDI: begin
                we3 = 1'b1;
                wd3 = rd1 + imm_i;
            end

            OP_JAL: begin
                we3 = 1'b1;
                wd3 = pc + 32'd4;
                pc_next = pc + imm_j;
            end

            OP_BEQ: begin
                if (rd1 == rd2) begin
                    pc_next = pc + imm_b;
                end
            end

            default: ; 
        endcase
    end
endmodule