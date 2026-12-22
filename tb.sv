module tb;
    logic clk = 0;

    core core(.clk(clk));

    always #5 clk = ~clk;

    initial begin
        // Create lw instruction
        core.iram.ram[1000] = 8'h03;
        core.iram.ram[1001] = 8'hA3;
        core.iram.ram[1002] = 8'hC4;
        core.iram.ram[1003] = 8'hFF;

        core.regfile.registers[9] = 778;
        core.dram.ram[774] = 233;

        @(posedge clk);
        #1;
        assert (core.regfile.registers[6] == 233);
        else $error("FAILED: RESULT: %d", core.regfile.registers[6]);
        $display("PASSED: RESULT = %d", core.regfile.registers[6]);

        $finish;
    end
endmodule