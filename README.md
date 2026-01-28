ISA CPU Design (Verilog)
=======================

This repository contains a custom ISA CPU design implemented in Verilog HDL.
The project includes the datapath, control unit (FSM), ALU, register file, memory,
and a complete testbench for simulation and verification.

Project Structure
-----------------

isa-cpu-design/
  src/        CPU main modules (Verilog)
  tb/         Testbench files
  program/    Program/HEX file used for testing
  images/     Datapath and FSM diagrams
  docs/       Project report/documentation
  README.md
  LICENSE

Modules
-------

Source files (src/):
- cpu_top.v        Top-level CPU module
- control_unit.v   FSM control unit
- alu.v            Arithmetic Logic Unit
- register_file.v  Register file
- memory.v         Memory module

Testbench (tb/):
- cpu_top_tb.v     CPU simulation testbench

Program (program/):
- prog.hex         Test program

Documentation
-------------

- docs/ISA-REPORT-final.pdf
- images/datapath.jpg
- images/fsm.jpg

Simulation
----------

This project can be simulated using ModelSim/QuestaSim or any Verilog simulator.

Steps:
1. Compile all Verilog files in src/ and tb/
2. Run the testbench cpu_top_tb.v
3. The CPU loads the program from program/prog.hex

Author
------

Yazan Aqtash
GitHub: https://github.com/Yazanoov-eng

License
-------

MIT License
