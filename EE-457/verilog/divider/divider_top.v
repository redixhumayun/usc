module divider_top (
  input clk,
  input reset,
  input[7:0] numerator,
  input[7:0] denominator,

  output[7:0] quotient,
  output[7:0] remainder
);

wire rem_sel;
wire rem_en;
wire div_en;
wire quo_clear;
wire quo_inc;
wire sub_non_negative;

controller ctrl(
  .clk(clk),
  .reset(reset),
  .sub_non_negative(sub_non_negative),
  .rem_sel(rem_sel),
  .rem_en(rem_en),
  .div_en(div_en),
  .quo_clear(quo_clear),
  .quo_inc(quo_inc)
);

divider div(
  .clk(clk),
  .reset(reset),
  .numerator(numerator),
  .denominator(denominator),
  .rem_sel(rem_sel),
  .rem_en(rem_en),
  .div_en(div_en),
  .quo_clear(quo_clear),
  .quo_inc(quo_inc),
  .remainder(remainder),
  .quotient(quotient),
  .sub_non_negative(sub_non_negative)
);

endmodule