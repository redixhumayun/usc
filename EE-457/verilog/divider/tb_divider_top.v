`timescale 1ns/1ps

module tb_divider_top();

  reg clk;
  reg reset;

  reg[7:0] numerator;
  reg[7:0] denominator;

  wire[7:0] quotient;
  wire[7:0] remainder; 

  divider_top d_top(
    .clk(clk),
    .reset(reset),
    .numerator(numerator),
    .denominator(denominator),
    .quotient(quotient),
    .remainder(remainder)
  );

  initial begin
    clk = 0;
  end 
  
  always begin
    #5 clk = ~clk;
  end

  initial begin
    reset = 1;
    numerator = 8'd13;
    denominator = 8'd4;

    $dumpfile("dump.vcd");
    $dumpvars(0, tb_divider_top);

    #12;
    reset = 0;

    #100;

    $finish;
  end

endmodule
