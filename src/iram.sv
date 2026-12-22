module iram (
    input logic [31:0] a,
    output logic [31:0] rd
);
    // 1 KiB
    logic [7:0] ram [1023:0];
    assign rd = {
        ram[a + 3],
        ram[a + 2],
        ram[a + 1],
        ram[a]
    };
endmodule