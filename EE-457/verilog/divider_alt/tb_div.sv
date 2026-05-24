`timescale 1ns/1ps
module tb_div;
  // testbench signals
  logic clk;
  logic rst;
  logic start;
  logic ack;
  logic [3:0] x_in;
  logic [3:0] y_in;
  logic [3:0] quo;
  logic [3:0] rem;
  integer cycles_waited;
  integer max_cycles;

  // instantiate DUT
  div dut(
    .clk(clk),
    .rst(rst),
    .start(start),
    .ack(ack),
    .x_in(x_in),
    .y_in(y_in),
    .quo(quo),
    .rem(rem)
  );

  // clock
  initial clk = 0;
  always #5 clk = ~clk; // 10ns period

  initial begin
    // optional VCD dump for waveform viewers
    $dumpfile("tb_div.vcd");
    $dumpvars(0, tb_div);

    // initialize
    rst   = 1;
    start = 0;
    ack   = 0;
    x_in  = 4'd0;
    y_in  = 4'd0;

    // hold reset for a couple cycles
    #12;
    rst = 0;

    // set inputs for 13 / 4
    x_in = 4'd13;
    y_in = 4'd4;

    // pulse start for one cycle
    #10 start = 1;
    #10 start = 0;

    // Wait for DUT to enter DONE state with a bounded timeout.
    // For this divider, DONE should be reached within x_in+1 clocks.
    max_cycles = x_in + 1;
    cycles_waited = 0;
    while ((dut.state != 3'b001) && (cycles_waited < max_cycles)) begin
      @(posedge clk);
      cycles_waited = cycles_waited + 1;
    end

    if (dut.state != 3'b001) begin
      $display("TIMEOUT: DUT did not reach DONE within %0d clocks (waited %0d)", max_cycles, cycles_waited);
      $finish;
    end

    #1; // small settle

    $display("Result: quo=%0d rem=%0d", quo, rem);
    if (quo == 4'd3 && rem == 4'd1) begin
      $display("PASS: 13/4 => quo=3 rem=1");
    end else begin
      $display("FAIL: expected quo=3 rem=1, got quo=%0d rem=%0d", quo, rem);
    end

    // acknowledge and finish
    ack = 1;
    #10 ack = 0;
    #20 $finish;
  end
endmodule
