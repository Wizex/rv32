module dram (
    input logic clk,
    input logic [31:0] a,
    output logic [31:0] rd
);
    // 1 KiB
    logic [7:0] ram [1023:0];
    always_ff @(posedge clk) begin
        rd <= {
            ram[a + 3],
            ram[a + 2],
            ram[a + 1],
            ram[a]
        };
    end
endmodule