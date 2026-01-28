module register_file (
    input wire clk,
    input wire reset,
    input wire reg_write,
    input wire [2:0] read_reg1,
    input wire [2:0] read_reg2,
    input wire [2:0] write_reg,
    input wire [15:0] write_data,
    output reg [15:0] read_data1,
    output reg [15:0] read_data2
);
    reg [15:0] registers [7:0];
    integer i;
    
    // Read logic (combinational)
    always @(*) begin
        read_data1 = registers[read_reg1];
        read_data2 = registers[read_reg2];
    end
    
    // Write logic (synchronous)
    always @(posedge clk,posedge reset) begin
        if (reset) begin
            for (i = 0; i < 8; i = i + 1)
                registers[i] <= 16'b0;
        end else if (reg_write && write_reg != 3'd0) begin
            registers[write_reg] <= write_data;
            $display("[RF WRITE] R%0d <= 0x%04h (%0d)", write_reg, write_data, write_data);
        end
    end
    
    // Debug display of register contents (can be disabled for synthesis)
    always @(posedge clk) begin
        if (!reset && reg_write && write_reg != 3'd0) begin
            $display("[RF STATE] R0=%0d R1=%0d R2=%0d R3=%0d R4=%0d R5=%0d R6=%0d R7=%0d", 
                     registers[0], registers[1], registers[2], registers[3],
                     registers[4], registers[5], registers[6], registers[7]);
        end
    end
endmodule
