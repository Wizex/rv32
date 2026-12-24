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

        // 1020: beq x4, x5, 8 (not taken)
        @(posedge clk);
        #1;
        assert (core.pc == 32'd1024)
            $display("PASSED: beq not taken, PC = %0d", core.pc);
        else $error("FAILED: beq not taken, PC = %0d, expected 1024", core.pc);

        // 1024: beq x4, x4, 8 (taken, skips nop at 1028)
        @(posedge clk);
        #1;
        assert (core.pc == 32'd1032)
            $display("PASSED: beq taken, PC = %0d", core.pc);
        else $error("FAILED: beq taken, PC = %0d, expected 1032", core.pc);

        // 1032: jal x1, 8 (forward)
        @(posedge clk);
        #1;
        assert (core.pc == 32'd1040)
            $display("PASSED: jal forward, PC = %0d", core.pc);
        else $error("FAILED: jal forward, PC = %0d, expected 1040", core.pc);
        assert (core.regfile.registers[1] == 32'd1036)
            $display("PASSED: jal link, x1 = %0d", core.regfile.registers[1]);
        else $error("FAILED: jal link, x1 = %0d, expected 1036", core.regfile.registers[1]);

        // 1040: jal x10, -4 (backward)
        @(posedge clk);
        #1;
        assert (core.pc == 32'd1036)
            $display("PASSED: jal backward, PC = %0d", core.pc);
        else $error("FAILED: jal backward, PC = %0d, expected 1036", core.pc);
        assert (core.regfile.registers[10] == 32'd1044)
            $display("PASSED: jal link, x10 = %0d", core.regfile.registers[10]);
        else $error("FAILED: jal link, x10 = %0d, expected 1044", core.regfile.registers[10]);

        $finish;
    end
endmodule