`timescale 1ns/1ps
module control_unit (
    input  wire        clk,
    input  wire        reset,
    input  wire [4:0]  opcode,
    input  wire [2:0]  func3,
    input  wire        Z_in,

    output reg         IRWrite,
    output reg         MDRWrite,
    output reg         PCWrite,
    output reg         PCWriteCond,
    output reg  [1:0]  PCSource,
    output reg         RegWrite,
    output reg         RegDst,
    output reg         MemtoReg,
    output reg         MemRead,
    output reg         MemWrite,
    output reg         ALUSrcA,
    output reg  [1:0]  ALUSrcB,
    output reg  [4:0]  ALUOp,  // Changed from 4 bits to 5 bits
    output reg  [2:0]  state,
    output reg         branch_condition
);
    localparam S_IF  = 3'd0,
               S_ID  = 3'd1,
               S_EX  = 3'd2,
               S_MEM = 3'd3,
               S_WB  = 3'd4;

    // Opcodes - Only the 20 instructions you specified
    localparam OP_ADD   = 5'b00000, OP_SUB   = 5'b00001, OP_INC   = 5'b00010, OP_DEC   = 5'b00011;
    localparam OP_AND   = 5'b00100, OP_OR    = 5'b00101, OP_XOR   = 5'b00110, OP_NOT   = 5'b00111;
    localparam OP_SHL   = 5'b01000, OP_SHR   = 5'b01001, OP_CMP   = 5'b01010, OP_TEST  = 5'b01011;
    localparam OP_MOV   = 5'b01100, OP_ADDI  = 5'b01101, OP_SUBI  = 5'b01110, OP_LW    = 5'b01111;
    localparam OP_SW    = 5'b10000, OP_JZ    = 5'b10001, OP_JNZ   = 5'b10010, OP_JMP   = 5'b10011;

    // ALU Operation codes - Now 5 bits (keeping the same mapping as your 20 instructions)
    localparam A_ADD  = 5'b00000, A_SUB  = 5'b00001, A_INC  = 5'b00010, A_DEC  = 5'b00011;
    localparam A_AND  = 5'b00100, A_OR   = 5'b00101, A_XOR  = 5'b00110, A_NOT  = 5'b00111;
    localparam A_SHL  = 5'b01000, A_SHR  = 5'b01001, A_CMP  = 5'b01010, A_TEST = 5'b01011;
    localparam A_MOV  = 5'b01100, A_ADDI = 5'b01101, A_SUBI = 5'b01110, A_LW   = 5'b01111;
    localparam A_SW   = 5'b10000, A_JZ   = 5'b10001, A_JNZ  = 5'b10010, A_JMP  = 5'b10011;

    task set_defaults; begin
        IRWrite      = 0;
        MDRWrite     = 0;
        PCWrite      = 0;
        PCWriteCond  = 0;
        PCSource     = 2'b00;
        RegWrite     = 0;
        RegDst       = 0;
        MemtoReg     = 0;
        MemRead      = 0;
        MemWrite     = 0;
        ALUSrcA      = 0;
        ALUSrcB      = 2'b00;
        ALUOp        = A_ADD;
        branch_condition = 0;
    end endtask

    // State transition logic - Fixed timing
    always @(posedge clk) begin
        if (reset) 
            state <= S_IF;
        else case (state)
            S_IF:  state <= S_ID;
            S_ID:  state <= S_EX;
            S_EX:  begin
                // Memory operations need MEM stage
                if (opcode == OP_LW || opcode == OP_SW) 
                    state <= S_MEM;
                // Branches and jumps go directly back to IF
                else if (opcode == OP_JZ || opcode == OP_JNZ || opcode == OP_JMP) 
                    state <= S_IF;
                // All other operations go to WB
                else 
                    state <= S_WB;
            end
            S_MEM: state <= (opcode == OP_LW) ? S_WB : S_IF;
            S_WB:  state <= S_IF;
            default: state <= S_IF;
        endcase
    end

    // Output logic - Fixed control signals
    always @(*) begin
        set_defaults();
        case (state)
            S_IF: begin
                // Fetch instruction, calculate PC+1
                IRWrite  = 1;
                ALUSrcA  = 0;      // PC
                ALUSrcB  = 2'b01;  // 1
                ALUOp    = A_ADD;  // PC + 1
            end

            S_ID: begin
                // Update PC to PC+1, prepare for execution
                PCWrite  = 1;
                PCSource = 2'b00;  // Use ALU result (PC+1)
                ALUSrcA  = 0;      // PC (for branch calculation)
                ALUSrcB  = 2'b10;  // Immediate (for branch target)
                ALUOp    = A_ADD;  // PC + offset
            end

            S_EX: begin
                case (opcode)
                    OP_ADD: begin 
                        ALUSrcA = 1; ALUSrcB = 2'b00; ALUOp = A_ADD; 
                    end
                    OP_SUB: begin 
                        ALUSrcA = 1; ALUSrcB = 2'b00; ALUOp = A_SUB; 
                    end
                    OP_INC: begin 
                        ALUSrcA = 1; ALUSrcB = 2'b01; ALUOp = A_INC; 
                    end
                    OP_DEC: begin 
                        ALUSrcA = 1; ALUSrcB = 2'b01; ALUOp = A_DEC; 
                    end
                    OP_AND: begin 
                        ALUSrcA = 1; ALUSrcB = 2'b00; ALUOp = A_AND; 
                    end
                    OP_OR: begin 
                        ALUSrcA = 1; ALUSrcB = 2'b00; ALUOp = A_OR; 
                    end
                    OP_XOR: begin 
                        ALUSrcA = 1; ALUSrcB = 2'b00; ALUOp = A_XOR; 
                    end
                    OP_NOT: begin 
                        ALUSrcA = 1; ALUSrcB = 2'b00; ALUOp = A_NOT; 
                    end
                    OP_SHL: begin 
                        ALUSrcA = 1; ALUSrcB = 2'b00; ALUOp = A_SHL; 
                    end
                    OP_SHR: begin 
                        ALUSrcA = 1; ALUSrcB = 2'b00; ALUOp = A_SHR; 
                    end
                    OP_MOV: begin 
                        ALUSrcA = 1; ALUSrcB = 2'b00; ALUOp = A_MOV; 
                    end
                    OP_CMP: begin 
                        ALUSrcA = 1; ALUSrcB = 2'b00; ALUOp = A_CMP; 
                    end
                    OP_TEST: begin 
                        ALUSrcA = 1; ALUSrcB = 2'b00; ALUOp = A_TEST; 
                    end
                    OP_ADDI: begin 
                        ALUSrcA = 1; ALUSrcB = 2'b10; ALUOp = A_ADD; 
                    end
                    OP_SUBI: begin 
                        ALUSrcA = 1; ALUSrcB = 2'b10; ALUOp = A_SUB; 
                    end
                    
                    // Memory operations
                    OP_LW, OP_SW: begin 
                        ALUSrcA = 1; ALUSrcB = 2'b10; ALUOp = A_ADD; 
                    end
                    
                    // Branch and jump operations - Fixed logic
                    OP_JZ: begin
                        PCSource = 2'b00;         // Use ALU result
                        PCWriteCond = 1;
                        branch_condition = Z_in;  // Branch if zero flag set
                        ALUSrcA = 0;              // PC
                        ALUSrcB = 2'b10;          // Offset
                        ALUOp = A_ADD;            // PC + offset
                    end
                    OP_JNZ: begin
                        PCSource = 2'b00;         // Use ALU result  
                        PCWriteCond = 1;
                        branch_condition = ~Z_in; // Branch if zero flag clear
                        ALUSrcA = 0;              // PC
                        ALUSrcB = 2'b10;          // Offset
                        ALUOp = A_ADD;            // PC + offset
                    end
                    OP_JMP: begin
                        PCSource = 2'b10;         // Use jump target directly
                        PCWrite = 1;
                    end
                endcase
            end

            S_MEM: begin
                if (opcode == OP_LW) begin
                    MemRead  = 1;
                    MDRWrite = 1;
                end else if (opcode == OP_SW) begin
                    MemWrite = 1;
                end
            end

            S_WB: begin
                if (opcode == OP_LW) begin
                    MemtoReg = 1;
                    RegWrite = 1;
                end else if (opcode == OP_ADD || opcode == OP_SUB || opcode == OP_AND ||
                         opcode == OP_OR  || opcode == OP_XOR || opcode == OP_NOT ||
                         opcode == OP_SHL || opcode == OP_SHR || opcode == OP_MOV ||
                         opcode == OP_INC || opcode == OP_DEC ||
                         opcode == OP_ADDI || opcode == OP_SUBI) begin
                    MemtoReg = 0;
                    RegWrite = 1;
                end
                // CMP and TEST don't write to registers
            end
        endcase
    end
endmodule
