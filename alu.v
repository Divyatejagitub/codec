`timescale 1ns/1ps
module ALU(
    input  [3:0] A,
    input  [3:0] B,
    input  [2:0] ALU_Sel,   // uses same opcode encoding for ALU ops
    output reg [3:0] ALU_Out,
    output Zero
);
    always @(*) begin
        case(ALU_Sel)
            3'b001: ALU_Out = A + B;   // ADD
            3'b010: ALU_Out = A - B;   // SUB
            3'b011: ALU_Out = A & B;   // AND
            3'b100: ALU_Out = A | B;   // OR
            default: ALU_Out = 4'b0000; // for other opcodes
        endcase
    end
    assign Zero = (ALU_Out == 4'b0000);
endmodule
