module alu (
    input  [15:0] a,
    input  [15:0] b,
    input  [4:0]  alu_op,
    input  [3:0]  shamt,
    output reg [15:0] result,
    output reg Z_flag
);
    wire signed [15:0] a_signed = $signed(a);
    wire signed [15:0] b_signed = $signed(b);
    reg  signed [15:0] result_signed;
    
    always @(*) begin
        result = 16'b0;
        result_signed = 16'sb0;
        Z_flag = 0;
        
        case (alu_op)
            5'b00000: begin // ADD
                result_signed = a_signed + b_signed;
                result = result_signed;
                Z_flag = (result == 0);
            end
            5'b00001: begin // SUB
                result_signed = a_signed - b_signed;
                result = result_signed;
                Z_flag = (result == 0);
            end
            5'b00010: begin // INC
                result_signed = a_signed + 1;
                result = result_signed;
                Z_flag = (result == 0);
            end
            5'b00011: begin // DEC
                result_signed = a_signed - 1;
                result = result_signed;
                Z_flag = (result == 0);
            end
            5'b00100: begin // AND
                result = a & b;
                Z_flag = (result == 0);
            end
            5'b00101: begin // OR
                result = a | b;
                Z_flag = (result == 0);
            end
            5'b00110: begin // XOR
                result = a ^ b;
                Z_flag = (result == 0);
            end
            5'b00111: begin // NOT
                result = ~a;
                Z_flag = (result == 0);
            end
            5'b01000: begin // SHL (logical shift left)
                result = a << shamt;
                Z_flag = (result == 0);
            end
            5'b01001: begin // SHR (arithmetic right shift)
                result = a >>> shamt;
                Z_flag = (result == 0);
            end
            5'b01010: begin // CMP (compare) - sets flags only
                Z_flag = (a_signed == b_signed);
                result = 16'b0; // Don't change result for compare
            end
            5'b01011: begin // TEST (bitwise AND, only sets flags)
                Z_flag = ((a & b) == 0);
                result = 16'b0; // Don't change result for test
            end
            5'b01100: begin // MOV
                result = a;
                Z_flag = (result == 0);
            end
            default: begin
                result = 16'hDEAD;
                Z_flag = 0;
            end
        endcase
    end
endmodule
