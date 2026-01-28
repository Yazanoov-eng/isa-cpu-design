`timescale 1ns/1ps
module cpu_top_tb;
    reg clk = 0;
    reg reset = 1;
    reg [15:0] external_instr;
    
    wire [15:0] dbg_PC;
    wire [15:0] dbg_IR;
    wire [2:0] dbg_state;
    
    integer i, cycle;
    initial i = 0;  // init for waveform: avoid X on i
    
    // Generate clock - 100MHz (10ns period)
    always #5 clk = ~clk;
    
    // CPU instantiation
    cpu_top #(.WIDTH(16), .ADDR_W(9)) DUT (
        .clk(clk),
        .reset(reset),
        .external_instr(external_instr),
        .dbg_PC(dbg_PC),
        .dbg_IR(dbg_IR),
        .dbg_state(dbg_state)
    );
    
    // External instruction not used in normal operation
    // (CPU reads from internal memory)
    initial external_instr = 16'h0000;
    
    // Test sequence
    initial begin
        $display("=== CPU Testbench Started ===");
        $display("Time: %0t", $time);
        
        // Hold reset for a few cycles
        reset = 1;
        repeat(4) @(posedge clk);
        reset = 0;
        
        $display("Reset released at time %0t", $time);
        $display("");
        $display("Cycle | State | PC  | IR     | Instruction | Notes");
        $display("------|-------|-----|--------|-------------|------");
        
        cycle = 0;
        begin : simulation_loop
            while (cycle < 100) begin
                @(posedge clk);
                cycle = cycle + 1;
                
                $display("%5d | %5s | %3d | 0x%04h | %11s | %s", 
                         cycle, 
                         state_name(dbg_state), 
                         dbg_PC, 
                         dbg_IR, 
                         decode_instruction(dbg_IR),
                         get_notes(1'b0));
                
                // Stop if we hit the infinite loop at the end
                if (dbg_PC == 22 && cycle > 80) begin
                    $display("Reached program end (infinite loop) - stopping");
                    disable simulation_loop;
                end
            end
        end
        
        $display("");
        $display("=== Simulation Complete ===");
        $stop;
    end
    
    // Helper functions
    function [8*10:1] state_name;
        input [2:0] state;
        begin
            case (state)
                3'd0: state_name = "IF";
                3'd1: state_name = "ID";
                3'd2: state_name = "EX";
                3'd3: state_name = "MEM";
                3'd4: state_name = "WB";
                default: state_name = "???";
            endcase
        end
    endfunction
    
    function [8*15:1] decode_instruction;
        input [15:0] instr;
        reg [4:0] op;
        begin
            op = instr[15:11];
            case (op)
                5'b00000: decode_instruction = "ADD";
                5'b00001: decode_instruction = "SUB"; 
                5'b00010: decode_instruction = "INC";
                5'b00011: decode_instruction = "DEC";
                5'b00100: decode_instruction = "AND";
                5'b00101: decode_instruction = "OR";
                5'b00110: decode_instruction = "XOR";
                5'b00111: decode_instruction = "NOT";
                5'b01000: decode_instruction = "SHL";
                5'b01001: decode_instruction = "SHR";
                5'b01010: decode_instruction = "CMP";
                5'b01011: decode_instruction = "TEST";
                5'b01100: decode_instruction = "MOV";
                5'b01101: decode_instruction = "ADDI";
                5'b01110: decode_instruction = "SUBI";
                5'b01111: decode_instruction = "LW";
                5'b10000: decode_instruction = "SW";
                5'b10001: decode_instruction = "JZ";
                5'b10010: decode_instruction = "JNZ";
                5'b10011: decode_instruction = "JMP";
                default:  decode_instruction = "NOP";
            endcase
        end
    endfunction
    
    function [8*20:1] get_notes;
        input dummy; // Required input parameter for Verilog functions
        begin
            case (dbg_state)
                3'd0: get_notes = "Fetch";
                3'd1: get_notes = "Decode";
                3'd2: get_notes = "Execute";
                3'd3: get_notes = "Memory";
                3'd4: get_notes = "Writeback";
                default: get_notes = "";
            endcase
        end
    endfunction
    
    // Generate VCD file for waveform viewing
    initial begin
        $dumpfile("cpu_sim.vcd");
        $dumpvars(0, cpu_top_tb);
    end
    
endmodule
