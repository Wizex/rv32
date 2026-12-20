module dram (
    input logic clk,
    input logic [31:0] a,
    input logic we,
    input logic [31:0] wd,
    output logic [31:0] rd
);
    // 1 KiB
    logic [7:0] ram [1023:0];
    always_ff @(posedge clk) begin
        if (we) begin
            ram[a] = wd[7:0];
            ram[a + 1] = wd[15:8];
            ram[a + 2] = wd[23:16];
            ram[a + 3] = wd[31:24];
        end
        else begin
            rd <= {
                ram[a + 3],
                ram[a + 2],
                ram[a + 1],
                ram[a]
            };
        end
        
    end
endmodule