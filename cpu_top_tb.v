module cpu_top_tb;
    logic clk = 0;
    logic reset;

    cpu_top #(.INIT_FILE("C:/riscv/program.hex")) dut (.clk(clk), .reset(reset));

    always #5 clk = ~clk;

    int  errors = 0;
    bit  halted = 0;

    task automatic check(input logic [31:0] got, input logic [31:0] expected,
                         input string name);
        if (got === expected) $display("PASS: %s", name);
        else begin
            $display("FAIL: %s  got=%h expected=%h", name, got, expected);
            errors++;
        end
    endtask

    initial begin
        reset = 1;
        repeat (2) @(posedge clk);
        #1 reset = 0;

        // run until the final "j end" (0000006F) or a 3000-cycle timeout
        repeat (3000) begin
            @(posedge clk);
            if (dut.instr === 32'h0000006F) begin halted = 1; break; end
        end
        @(posedge clk); #1;

        if (!halted) begin
            $display("FAIL: program never reached its end loop");
            errors++;
        end

        // ===== CHECKS: replace this block for each program =====
check(dut.u_rf.regs[2],  32'h12345678, "lw");
check(dut.u_rf.regs[3],  32'h00000078, "lb byte 0");
check(dut.u_rf.regs[4],  32'h00000012, "lb byte 3");
check(dut.u_rf.regs[6],  32'hFFFFFF80, "lb sign-extends 0x80");
check(dut.u_rf.regs[7],  32'h00000080, "lbu zero-extends 0x80");
check(dut.u_rf.regs[9],  32'hFFFFFFFE, "lh sign-extends 0xFFFE");
check(dut.u_rf.regs[10], 32'h0000FFFE, "lhu zero-extends 0xFFFE");
        // =======================================================

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TESTS FAILED", errors);
        $finish;
    end
endmodule