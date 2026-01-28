module memory (
    input clk,
    input reset,
    input write_enable,
    input read_enable,
    input [8:0] address,
    input [8:0] instr_addr,
    input [15:0] write_data,
    output reg [15:0] read_data,
    output wire [15:0] instr
);
    reg [15:0] mem [0:511];
    integer i;
    
    initial begin
        // Initialize all memory to zero
        for (i = 0; i < 512; i = i + 1) mem[i] = 16'h0000;
        
        // Try to load program from hex file
        if ($fopen("prog.hex", "r")) begin
            $display("Loading memory from prog.hex");
            $readmemh("prog.hex", mem);
            $display("Successfully loaded prog.hex");
        end else begin
            $display("prog.hex not found, using hardcoded program");
            // Hardcoded program as fallback
            mem[0]  = 16'h6825;  // ADDI R1, R0, 5
            mem[1]  = 16'h6C4A;  // ADDI R2, R0, 10
            mem[2]  = 16'h08EA;  // ADD R3, R1, R2
            mem[3]  = 16'h41DC;  // SHL R3, R3, 1
            mem[4]  = 16'h19D8;  // DEC R3, R3
            mem[5]  = 16'h59C0;  // TEST R3, R0
            mem[6]  = 16'h9002;  // JNZ offset=2
            mem[7]  = 16'h2368;  // AND R6, R1, R2
            mem[8]  = 16'h32A8;  // XOR R5, R1, R2
            mem[9]  = 16'h3A20;  // NOT R4, R5
            mem[10] = 16'h62E0;  // MOV R7, R5
            mem[11] = 16'h829C;  // SW R3, 12(R2)
            mem[12] = 16'h7AAC;  // LW R5, 12(R2)
            mem[13] = 16'h2A48;  // OR R2, R1, R0
            mem[14] = 16'h4248;  // SHL R2, R2, 2
            mem[15] = 16'h4A4C;  // SHR R2, R2, 1
            mem[16] = 16'h5214;  // CMP R2, R5
            mem[17] = 16'h8803;  // JZ offset=3
            mem[18] = 16'h0AA4;  // SUB R2, R5, R1
            mem[19] = 16'h1A48;  // DEC R2, R2
            mem[20] = 16'h5200;  // CMP R2, R0
            mem[21] = 16'h9FFE;  // JNZ offset=-2
            mem[22] = 16'h9816;  // JMP to self
        end
        
        // Display first few instructions for debugging
        $display("Memory contents:");
        for (i = 0; i < 8; i = i + 1) begin
            $display("  mem[%2d] = 0x%04h", i, mem[i]);
        end
    end
    
    // Data memory read (synchronous)
    always @(posedge clk) begin
        if (reset) begin
            read_data <= 16'h0000;
        end else if (read_enable) begin
            read_data <= mem[address];
            $display("[MEM READ] addr=%0d data=0x%04h", address, mem[address]);
        end
    end
    
    // Data memory write (synchronous)
    always @(posedge clk) begin
        if (reset) begin
            // Don't reset the program memory, only data area if needed
        end else if (write_enable) begin
            mem[address] <= write_data;
            $display("[MEM WRITE] addr=%0d data=0x%04h", address, write_data);
        end
    end
    
    // Instruction fetch (combinational - always available)
    assign instr = mem[instr_addr];
    
endmodule
