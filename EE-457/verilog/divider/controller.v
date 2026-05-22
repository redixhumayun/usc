module controller (
  input clk,
  input reset,
  input sub_non_negative,

  output reg rem_sel,
  output reg rem_en,
  output reg div_en,
  output reg quo_clear,
  output reg quo_inc
);

reg [3:0] current_state;
reg [3:0] next_state;

localparam INIT = 4'b0001;
localparam COMPARE = 4'b0010;
localparam UPDATE = 4'b0100;
localparam DONE = 4'b1000;

always @(posedge clk) begin
  if (reset) begin
    current_state <= INIT;
  end else begin
    current_state <= next_state;
  end
end

always @(*) begin
  next_state = current_state;
  case (current_state)
    INIT  : begin
      next_state = COMPARE;
    end

    COMPARE : begin
      next_state = sub_non_negative == 1 ? UPDATE : DONE;
    end

    UPDATE  : begin
      next_state = COMPARE;
    end

    DONE  : begin
      next_state = DONE;
    end

    default : begin
      next_state = INIT;
    end
  endcase
end

always @(*) begin
  rem_sel = 0;
  rem_en = 0;
  div_en = 0;
  quo_clear = 0;
  quo_inc = 0;

  case (current_state)
    INIT  : begin
      rem_sel = 1;
      rem_en = 1;
      div_en = 1;
      quo_clear = 1;
    end

    COMPARE : begin
    end

    UPDATE  : begin
      rem_en = 1;
      quo_inc = 1;
    end

    DONE  : begin
    end
  endcase
end

endmodule
