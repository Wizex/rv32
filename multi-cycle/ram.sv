module ram (
    input logic clk,
    input logic we,
    input logic [31:0] a,
    input logic [31:0] wd,
    output logic [31:0] rd
);
    logic [7:0] mem [1023:0];

    always_ff @(posedge clk) begin
        if (we) begin
            mem[a] <= wd[7:0];
            mem[a + 1] <= wd[15:8];
            mem[a + 2] <= wd[23:16];
            mem[a + 3] <= wd[31:24];
        end
    end

    assign rd = {mem[a + 3], mem[a + 2], mem[a + 1], mem[a]};
endmodule