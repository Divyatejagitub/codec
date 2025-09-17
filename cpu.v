`timescale 1ns/1ps
module CPU(
    input clk,
    input rst
);
    // Program counter (4 bits for 16 instructions)
    reg [3:0] PC;

    // Program memory: 16 x 8-bit instructions
    reg [7:0] imem [0:15];

    // Data memory: 8 x 4-bit (3-bit addresses)
    reg [3:0] dmem [0:7];

    // Fetch instruction
    wire [7:0] instr = imem[PC];

    // Decode
    wire [2:0] opcode;
    wire [1:0] dst;
    wire [2:0] operand;
    ControlUnit CU(.instr(instr), .opcode(opcode), .dst(dst), .operand(operand));

    // For ALU ops we interpret operand[2:1] as src register index
    wire [1:0] src_idx = operand[2:1];

    // Register file
    wire [3:0] rdata1, rdata2;
    // write port will use dst as destination register
    wire write_enable;
    wire [3:0] wb_data;
    RegFile RF(.clk(clk), .rst(rst),
               .raddr1(dst), .raddr2(src_idx),
               .waddr(dst), .wdata(wb_data),
               .we(write_enable),
               .rdata1(rdata1), .rdata2(rdata2));

    // ALU
    wire [3:0] alu_out;
    wire zero;
    ALU alu(.A(rdata1), .B(rdata2), .ALU_Sel(opcode), .ALU_Out(alu_out), .Zero(zero));

    // write enable + write-back logic (combinational)
    assign write_enable = (opcode == 3'b001) || // ADD
                          (opcode == 3'b010) || // SUB
                          (opcode == 3'b011) || // AND
                          (opcode == 3'b100) || // OR
                          (opcode == 3'b101);   // LOAD

    assign wb_data = (opcode == 3'b101) ? dmem[operand] : alu_out; // LOAD uses dmem read

    // Memory write (STORE) happens on clock edge
    always @(posedge clk) begin
        if (!rst) begin
            if (opcode == 3'b110) begin // STORE
                dmem[operand] <= rdata1; // store value of register dst into dmem[address]
            end
        end
    end

    // PC update (synchronous)
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            PC <= 4'b0000;
        end else begin
            if (opcode == 3'b111) begin // JMP
                PC <= {1'b0, operand}; // fill MSB with 0
            end else begin
                PC <= PC + 1;
            end
        end
    end

    // ----- small initial program and data to demo; you can replace with $readmemh -----
    initial begin
        // Clear instruction memory
        integer i;
        for (i=0; i<16; i=i+1) imem[i] = 8'h00;

        // Program (8-bit instruction layout: [7:5]=opcode, [4:3]=dst, [2:0]=operand)
        // Example program:
        // imem[0] = LOAD R0, addr0          ; load dmem[0] -> R0
        // imem[1] = LOAD R1, addr1          ; load dmem[1] -> R1
        // imem[2] = ADD  R0, src=R1         ; R0 = R0 + R1
        // imem[3] = STORE R0, addr5         ; dmem[5] = R0
        // imem[4] = NOP
        // imem[5] = JMP  addr5              ; loop at address 5

        imem[0] = 8'hA0; // 101 00 000 -> LOAD R0, addr0
        imem[1] = 8'hA9; // 101 01 001 -> LOAD R1, addr1
        imem[2] = 8'h22; // 001 00 010 -> ADD  dst=00 (R0), src=01 (R1)
        imem[3] = 8'hC5; // 110 00 101 -> STORE src(R0) -> dmem[5]
        imem[4] = 8'h00; // NOP
        imem[5] = 8'hE5; // 111 00 101 -> JMP 5

        // Data memory initialize: dmem[0]=3, dmem[1]=2, others 0
        for (i=0; i<8; i=i+1) dmem[i] = 4'h0;
        dmem[0] = 4'd3;
        dmem[1] = 4'd2;
        dmem[5] = 4'd0;
    end
endmodule
