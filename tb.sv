module tb;
    logic clk = 0;

    core core(.clk(clk));

    always #5 clk = ~clk;

    logic [31:0] instructions [0:255];

    initial begin
        $readmemh("instructions.hex", instructions);
        for (int i = 0; i < 256; i++) begin
            core.iram.ram[1000 + 4*i]   = instructions[i][7:0];
            core.iram.ram[1000 + 4*i+1] = instructions[i][15:8];
            core.iram.ram[1000 + 4*i+2] = instructions[i][23:16];
            core.iram.ram[1000 + 4*i+3] = instructions[i][31:24];
        end

        core.regfile.registers[5] = 122;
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

        @(posedge clk);
        #1;
        assert (core.regfile.registers[4] == 251);
        else $error("FAILED: RESULT: %d", core.regfile.registers[4]);
        $display("PASSED: RESULT = %d", core.regfile.registers[4]);

        @(posedge clk);
        #1;
        assert (core.regfile.registers[7] == 246)
            $display("PASSED: addi negative imm, x7 = %0d", core.regfile.registers[7]);
        else $error("FAILED: addi negative imm, x7 = %0d, expected 246", core.regfile.registers[7]);

        @(posedge clk);
        #1;
        assert (core.regfile.registers[8] == 346)
            $display("PASSED: addi positive imm, x8 = %0d", core.regfile.registers[8]);
        else $error("FAILED: addi positive imm, x8 = %0d, expected 346", core.regfile.registers[8]);

        @(posedge clk);
        #1;
        assert (core.pc == 32'd1000)
            $display("PASSED: beq taken, PC = %0d", core.pc);
        else $error("FAILED: beq taken, PC = %0d, expected 1000", core.pc);

        core.iram.ram[1000] = 8'h63;
        core.iram.ram[1001] = 8'h04;
        core.iram.ram[1002] = 8'h52;
        core.iram.ram[1003] = 8'h00;

        @(posedge clk);
        #1;
        assert (core.pc == 32'd1004)
            $display("PASSED: beq not taken, PC = %0d", core.pc);
        else $error("FAILED: beq not taken, PC = %0d, expected 1004", core.pc);

        $finish;
    end
endmodule