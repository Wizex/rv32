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
    logic [31:0] rf [31:0];

    always_ff @(posedge clk) begin
        rd1 <= rf[a1];
        rd2 <= rf[a2];

        if (we3) begin
            rf[a3] <= wd3;
        end
    end
endmodule