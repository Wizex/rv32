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

        // Create sw instruction
        core.iram.ram[1004] = 8'h23;
        core.iram.ram[1005] = 8'hA4;
        core.iram.ram[1006] = 8'h64;
        core.iram.ram[1007] = 8'h00;

        core.regfile.registers[9] = 778;
        core.dram.ram[774] = 233;

        @(posedge clk);
        #1;
        assert (core.regfile.registers[6] == 233);
        else $error("FAILED: RESULT: %d", core.regfile.registers[6]);
        $display("PASSED: RESULT = %d", core.regfile.registers[6]);

        @(posedge clk);
        #1;
        assert (core.dram.ram[786] == 233);
        else $error("FAILED: RESULT: %d", core.dram.ram[786]);
        $display("PASSED: RESULT = %d", core.dram.ram[786]);

        $finish;
    end
endmodule