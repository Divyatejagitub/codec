`timescale 1ns/1ps

module tb;
  reg clk;
  reg rst;

  // Instantiate CPU (case-sensitive!)
  CPU uut (
    .clk(clk),
    .rst(rst)
  );

  // Clock generation
  initial begin
    clk = 0;
    forever #5 clk = ~clk;   // 10ns clock
  end

  // Reset
  initial begin
    rst = 1;
    #15 rst = 0;   // release reset after 15ns
  end

  // Dump + stop
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0);   // dump everything
    #200 $finish;
  end
endmodule
