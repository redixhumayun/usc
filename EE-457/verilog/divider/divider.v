module divider (
  input clk,
  input reset,
  input [7:0] numerator,
  input [7:0] denominator,
  input rem_sel,
  input rem_en,
  input div_en,
  input quo_clear,
  input quo_inc,

  output [7:0] remainder,
  output [7:0] quotient,
  output sub_non_negative // the overflow bit to determine whether division needs to continue
);

  wire [7:0] sub_result;
  wire [7:0] mux_result;
  reg [7:0] remainder_reg;
  reg[7:0] divisor_reg;
  reg[7:0] quotient_reg;

  assign sub_result = remainder_reg - divisor_reg;
  assign mux_result = rem_sel == 1 ? numerator : sub_result;
  assign sub_non_negative = remainder_reg >= divisor_reg;

  assign remainder = remainder_reg;
  assign quotient = quotient_reg;

  always @(posedge clk) begin
    if (reset) begin
      remainder_reg <= 0;
      divisor_reg <= 0;
      quotient_reg <= 0;
    end else begin
      if (rem_en) begin
        remainder_reg <= mux_result;
      end

      if (div_en) begin
        divisor_reg <= denominator;
      end

      if (quo_clear) begin
        quotient_reg <= 0;
      end else if (quo_inc) begin
        quotient_reg <= quotient_reg + 1;
      end
    end
  end

endmodule
