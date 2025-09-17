`timescale 1ns/1ps
module ControlUnit(
    input  [7:0] instr,
    output [2:0] opcode,
    output [1:0] dst,
    output [2:0] operand
);
    assign opcode  = instr[7:5];
    assign dst     = instr[4:3];
    assign operand = instr[2:0];
endmodule
