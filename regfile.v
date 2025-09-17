`timescale 1ns/1ps
module RegFile(
    input         clk,
    input         rst,
    input  [1:0]  raddr1,
    input  [1:0]  raddr2,
    input  [1:0]  waddr,
    input  [3:0]  wdata,
    input         we,
    output [3:0]  rdata1,
    output [3:0]  rdata2
);
    reg [3:0] regs [3:0]; // 4 registers of 4 bits

    integer i;
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i=0; i<4; i=i+1) regs[i] <= 4'b0000;
        end else begin
            if (we) regs[waddr] <= wdata;
        end
    end

    // asynchronous read ports
    assign rdata1 = regs[raddr1];
    assign rdata2 = regs[raddr2];

    // allow hierarchical access to regs if needed (sim only)
    // regs is internal; you can inspect via hierarchical path in simulator: uut.RF.regs[0], etc.
endmodule
