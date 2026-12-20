module pc (
    input logic clk
); 
    logic [31:0] pc = 'h1000;

    always_ff @(posedge clk) begin
        if (clk) pc <= pc + 'd4;
    end
endmodule