module div (
  input  logic       clk,
  input  logic       rst,
  input  logic       start,
  input  logic       ack,
  input  logic [3:0] x_in,
  input  logic [3:0] y_in,
  output logic [3:0] quo,
  output logic [3:0] rem
);
  localparam IDLE = 3'b100,
             COMP = 3'b010,
             DONE = 3'b001;

  reg [2:0]  state;
  reg [3:0]  x;
  reg [3:0]  y;

  // replace any code as needed
  always @(posedge clk) begin
    if (rst) begin
      state <= IDLE;
    end else begin
      case (state)
          IDLE: begin
            x <= x_in;
            y <= y_in;
            rem <= x_in;
            quo <= 0;
            state <= COMP;
          end
          COMP: begin
            if (rem >= y) begin
              rem <= rem - y;
              quo <= quo + 1;
              state <= COMP;
            end else begin
              state <= DONE;
            end
          end
          DONE: begin
            if (ack) begin
              state <= IDLE;
            end else begin
              state <= DONE;
            end
          end
      endcase
    end
  end


endmodule
