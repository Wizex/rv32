module core (
    input logic clk
);
    pc pc(.clk(clk));

    logic [31:0] instr;
    logic we3;
    logic [5:0] a1;
    logic [4:0] a2;
    logic [4:0] a3;
    logic [31:0] wd3;
    logic [31:0] rd1;
    logic [31:0] rd2;

    iram iram(
        .a(pc.pc),
        .rd(instr)
    );

    logic [31:0] data;
    logic we, wd;

    dram dram(
        .clk(clk),
        .a(pc.pc),
        .we(we),
        .wd(wd),
        .rd(data)
    );

    regfile regfile(
        .clk(clk),
        .we3(we3),
        .a1(a1),
        .a2(a2),
        .a3(a3),
        .wd3(wd3),
        .rd1(rd1),
        .rd2(rd2)
    )

    always_ff @(posedge clk) begin
        // lw
        if (instr[6:0] == 'b11) begin
            a1 <= instr[19:15];
            assign ram = rd1 + instr[31:20];
            dram.a <= ram;
        end
        else if (instr[6:0] == 'b0100011) begin
            a1 <= instr[19:15];
            assign ram = rd1 + instr[31:20];
            dram.a <= ram;
        end
    end

endmodule