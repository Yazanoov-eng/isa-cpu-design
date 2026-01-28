`timescale 1ns/1ps
module cpu_top #(
    parameter WIDTH = 16,
    parameter ADDR_W = 9
)(
    input wire clk,
    input wire reset,
    input wire [WIDTH-1:0] external_instr,
    
    output wire [WIDTH-1:0] dbg_PC,
    output wire [WIDTH-1:0] dbg_IR,
    output wire [2:0] dbg_state
);

    // Internal datapath registers
    reg [WIDTH-1:0] PC;
    reg [WIDTH-1:0] IR;
    reg [WIDTH-1:0] MDR;
    reg [WIDTH-1:0] A, B;
    reg [WIDTH-1:0] ALUOut;
    
    // Control signals
    wire IRWrite, MDRWrite, PCWrite, PCWriteCond;
    wire [1:0] PCSource;
    wire RegWrite, RegDst, MemtoReg;
    wire MemRead, MemWrite;
    wire ALUSrcA;
    wire [1:0] ALUSrcB;
    wire [4:0] ALUOp;
    wire branch_condition;
    wire Z_flag;
    
    // Instruction fields - Fixed field assignments
    wire [4:0] opcode = IR[15:11];
    wire [2:0] rd = IR[10:8];    // Source register 1 or destination
    wire [2:0] rt = IR[7:5];     // Target register (destination)  
    wire [2:0] rb = IR[4:2];     // Source register 2
    wire [4:0] immediate = IR[4:0];
    wire [10:0] jump_addr = IR[10:0];
    wire [15:0] sign_ext_imm = {{11{immediate[4]}}, immediate};
    wire [15:0] jump_target = {{5{jump_addr[10]}}, jump_addr};
    
    // ALU signals
    wire [WIDTH-1:0] alu_a, alu_b, alu_result;
    wire [3:0] shamt = rb;
    
    // Register file signals
    wire [WIDTH-1:0] reg_data1, reg_data2;
    wire [WIDTH-1:0] write_data;
    wire [2:0] write_reg;
    
    // Memory signals
    wire [WIDTH-1:0] mem_read_data;
    wire [WIDTH-1:0] mem_instr;
    
    // Debug outputs
    assign dbg_PC = PC;
    assign dbg_IR = IR;
    
    // ALU input multiplexers
    assign alu_a = ALUSrcA ? A : PC;
    assign alu_b = (ALUSrcB == 2'b00) ? B :
                   (ALUSrcB == 2'b01) ? 16'd1 :
                   (ALUSrcB == 2'b10) ? sign_ext_imm :
                   jump_target; // ALUSrcB == 2'b11 for jumps
    
    // Write data and register selection
    assign write_data = MemtoReg ? MDR : ALUOut;
    assign write_reg = rt; // Target register for writes
    
    // Control Unit instantiation
    control_unit CU (
        .clk(clk),
        .reset(reset),
        .opcode(opcode),
        .func3(rb), // Use rb as func3
        .Z_in(Z_flag),
        
        .IRWrite(IRWrite),
        .MDRWrite(MDRWrite),
        .PCWrite(PCWrite),
        .PCWriteCond(PCWriteCond),
        .PCSource(PCSource),
        .RegWrite(RegWrite),
        .RegDst(RegDst),
        .MemtoReg(MemtoReg),
        .MemRead(MemRead),
        .MemWrite(MemWrite),
        .ALUSrcA(ALUSrcA),
        .ALUSrcB(ALUSrcB),
        .ALUOp(ALUOp),
        .branch_condition(branch_condition),
        .state(dbg_state)
    );
    
    // Register File instantiation  
    register_file RF (
        .clk(clk),
        .reset(reset),
        .reg_write(RegWrite),
        .read_reg1(rd),    // First source register
        .read_reg2(rb),    // Second source register  
        .write_reg(write_reg),
        .write_data(write_data),
        .read_data1(reg_data1),
        .read_data2(reg_data2)
    );
    
    // ALU instantiation
    alu ALU (
        .a(alu_a),
        .b(alu_b),
        .alu_op(ALUOp),
        .shamt(shamt),
        .result(alu_result),
        .Z_flag(Z_flag)
    );
    
    // Memory instantiation
    memory MEM (
        .clk(clk),
        .reset(reset),
        .write_enable(MemWrite),
        .read_enable(MemRead),
        .address(ALUOut[8:0]),
        .instr_addr(PC[8:0]),
        .write_data(B),
        .read_data(mem_read_data),
        .instr(mem_instr)
    );
    
    // Datapath registers and control logic
    always @(posedge clk) begin
        if (reset) begin
            PC <= 16'h0000;
            IR <= 16'h0000;
            MDR <= 16'h0000;
            A <= 16'h0000;
            B <= 16'h0000;
            ALUOut <= 16'h0000;
        end else begin
            // Always update ALU output
            ALUOut <= alu_result;
            
            // Always load A and B from register file
            A <= reg_data1;
            B <= reg_data2;
            
            // Update IR when needed
            if (IRWrite) begin
                IR <= mem_instr;
            end
            
            // Update MDR when needed
            if (MDRWrite) begin
                MDR <= mem_read_data;
            end
            
            // Update PC based on control signals
            if (PCWrite || (PCWriteCond && branch_condition)) begin
                case (PCSource)
                    2'b00: PC <= ALUOut;               // Normal increment or branch
                    2'b01: PC <= ALUOut;               // Branch target
                    2'b10: PC <= jump_target;          // Jump target  
                    2'b11: PC <= PC;                   // Hold PC
                endcase
            end
        end
    end
    
endmodule