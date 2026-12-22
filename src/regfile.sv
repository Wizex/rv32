module regfile(
    input logic clk,
    input logic we3,
    input logic [4:0] a1,
    input logic [4:0] a2,
    input logic [4:0] a3,
    input logic [31:0] wd3,
    output logic [31:0] rd1,
    output logic [31:0] rd2
);
    logic [31:0] registers [31:0];

    always_ff @(posedge clk) begin
        if (we3) begin
            registers[a3] <= wd3;
        end
    end

    always_comb begin
        rd1 = registers[a1];
        rd2 = registers[a2];
    end
endmodule