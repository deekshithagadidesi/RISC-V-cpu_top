`timescale 1ns / 1ps
module cpu_top #(
    parameter INIT_FILE = "C:/Program Files/programm.hex.txt",
    parameter [31:0] RESET_PC = 32'h00000000
)(
    input logic clk,
    input logic reset
);

    // ---------- wires ----------
    logic [31:0] pc_q, next_pc, pc_plus4;
    logic [31:0] instr, imm;
    logic [31:0] rs1_data, rs2_data;
    logic [31:0] alu_a, alu_b, alu_result;
    logic [31:0] mem_rdata, wb_data;
    logic        alu_zero, branch_taken;

    // control signals
    logic        reg_write, alu_src_a, alu_src_b, mem_read, mem_write;
    logic        branch, jal, jalr;
    logic [1:0]  wb_sel;
    logic [3:0]  alu_ctrl;

    // ---------- instruction fields ----------
    logic [6:0] opcode;
    logic [4:0] rd, rs1, rs2;
    logic [2:0] funct3;
    logic       funct7_b5;

    assign opcode    = instr[6:0];
    assign rd        = instr[11:7];
    assign funct3    = instr[14:12];
    assign rs1       = instr[19:15];
    assign rs2       = instr[24:20];
    assign funct7_b5 = instr[30];

    // ---------- fetch ----------
    pc #(.RESET_PC(RESET_PC)) u_pc (
        .clk(clk), .reset(reset),
        .next_pc(next_pc), .pc(pc_q)
    );

    instruction_mem #(.DEPTH(256), .INIT_FILE(INIT_FILE)) u_imem (
        .addr(pc_q), .instr(instr)
    );

    // ---------- decode ----------
    control_unit u_ctrl (
        .opcode(opcode), .funct3(funct3), .funct7_b5(funct7_b5),
        .reg_write(reg_write), .alu_src_a(alu_src_a), .alu_src_b(alu_src_b),
        .mem_read(mem_read), .mem_write(mem_write), .wb_sel(wb_sel),
        .branch(branch), .jal(jal), .jalr(jalr), .alu_ctrl(alu_ctrl)
    );

    imm_gen u_immgen (
        .instr(instr), .imm(imm)
    );

    regfile u_rf (
        .clk(clk), .we(reg_write),
        .rs1(rs1), .rs2(rs2), .rd(rd), .wd(wb_data),
        .rd1(rs1_data), .rd2(rs2_data)
    );

    // ---------- execute ----------
    assign alu_a = alu_src_a ? pc_q : rs1_data;
    assign alu_b = alu_src_b ? imm  : rs2_data;

    alu u_alu (
        .a(alu_a), .b(alu_b), .alu_ctrl(alu_ctrl),
        .result(alu_result), .zero(alu_zero)
    );

    branch_cmp u_bcmp (
        .a(rs1_data), .b(rs2_data), .funct3(funct3), .taken(branch_taken)
    );

    pc_next u_pcnext (
        .pc(pc_q), .imm(imm), .rs1_data(rs1_data),
        .branch(branch), .branch_taken(branch_taken),
        .jal(jal), .jalr(jalr),
        .pc_plus4(pc_plus4), .next_pc(next_pc)
    );

    // ---------- memory ----------
    data_mem #(.DEPTH(256)) u_dmem (
        .clk(clk), .mem_write(mem_write), .mem_read(mem_read),
        .funct3(funct3), .addr(alu_result), .wdata(rs2_data),
        .rdata(mem_rdata)
    );

    // ---------- writeback ----------
    always_comb begin
        case (wb_sel)
            2'b00:   wb_data = alu_result;
            2'b01:   wb_data = mem_rdata;
            2'b10:   wb_data = pc_plus4;
            default: wb_data = 32'h0;
        endcase
    end

endmodule