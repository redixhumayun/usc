// EE457 RTL Exercises
// min_max_finder_part1.v (Part 1 uses two comparison units)
// Written by Nasir Mohyuddin, Gandhi Puvvada
// June 5, 2010
// Given an array of 16 unsigned 8-bit numbers, we need to find the maximum and minimum number

// Students: complete the data-path and state-transition operations in load and comp states.
`timescale 1 ns / 100 ps

module min_max_finder_part1 (
    max,
    min,
    start,
    clk,
    reset,
    qi,
    ql,
    qc,
    qd
);

input start;
input clk;
input reset;
output [7:0] max;
output [7:0] min;
output qi;
output ql;
output qc;
output qd;

reg [7:0] m [0:15];
// reg [7:0] x;
reg [3:0] state;
reg [7:0] max;
reg [7:0] min;
reg [3:0] i;

localparam
    st_ini  = 4'b0001,
    st_load = 4'b0010,
    st_comp = 4'b0100,
    st_done = 4'b1000;

localparam max_count = 4'd15;

assign {qd, qc, ql, qi} = state;

always @(posedge clk, posedge reset) begin : cu_n_du
    if (reset) begin
        state <= st_ini;
        i <= 4'bxxxx;
        max <= 8'bxxxxxxxx;
        min <= 8'bxxxxxxxx;
        // x <= 8'bxxxxxxxx; // avoid recirculating mux controlled by reset
    end else begin
        case (state)
            st_ini: begin
                // state transitions in the control unit
                if (start)
                    state <= st_load;

                // rtl operations in the data path
                i <= 0;
            end

            st_load: begin
                // complete the data-path operations
                // load m[i] into max
                // load m[i] into min
                // increment i
                max <= m[i];
                min <= m[i];
                i <= i + 1;

                // state transitions in the control unit
                // transition unconditionally to st_comp
                state <= st_comp;
            end

            st_comp: begin
                // complete the data-path operations
                // if m[i] is greater than max, then load max with m[i]
                // if m[i] is less than min, then load min with m[i]
                if (m[i] >= max) begin
                    max <= m[i];
                end else if (m[i] <= min) begin
                    min <= m[i];
                end

                // state transitions in the control unit
                // if i reaches terminal count, transition to st_done
                // otherwise remain in st_comp
                if (i == max_count) begin
                    state <= st_done;
                end

                // increment i outside conditional branches
                i <= i + 1;
            end

            st_done: begin
                // state transitions in the control unit
                state <= st_ini;
            end
        endcase
    end
end

endmodule

