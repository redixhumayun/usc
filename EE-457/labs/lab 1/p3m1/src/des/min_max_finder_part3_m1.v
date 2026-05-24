// EE457 RTL Exercises
// min_max_finder_part3_m1.v (Part 3 method 1 uses one comparison unit like part 2)
// Written by Gandhi Puvvada
// June 4, 2010,
// Given an array of 16 unsigned 8-bit numbers, we need to find the maximum and the minimum number

`timescale 1 ns / 100 ps

module min_max_finder_part3_m1 (
    max,
    min,
    start,
    clk,
    reset,
    qi,
    ql,
    qcmx,
    qcmnf,
    qcmn,
    qcmxf,
    qd
);

input start, clk, reset;
output [7:0] max, min;
output qi, ql, qcmx, qcmnf, qcmn, qcmxf, qd;

reg [7:0] m [0:15];

reg [6:0] state;
reg [7:0] max;
reg [7:0] min;
reg [3:0] i;

localparam
    st_ini  = 7'b0000001, // "Initial" state
    st_load = 7'b0000010, // "Load Max and Min with 1st Element" state
    st_cmx  = 7'b0000100, // "Compare each number with Max and Update Max if needed" state
    st_cmnf = 7'b0001000, // "Compare with Min for the first time after a sequence of comparisons in st_cmx" state
    st_cmn  = 7'b0010000, // "Compare each number with Min and Update Min if needed" state
    st_cmxf = 7'b0100000, // "Compare with Max for the first time after a sequence of comparisons in st_cmn" state
    st_done = 7'b1000000; // "Done finding Min and Max" state

localparam max_count = 4'd15;

assign {qd, qcmxf, qcmn, qcmnf, qcmx, ql, qi} = state;

always @(posedge clk, posedge reset) begin : cu_n_du
    if (reset) begin
        state <= st_ini;
        i <= 4'bxxxx; // to avoid recirculating mux controlled by reset
        max <= 8'bxxxxxxxx;
        min <= 8'bxxxxxxxx;
    end else begin
        case (state)
            st_ini: begin
                // state transitions in the control unit
                if (start)
                    state <= st_load;

                // RTL operations in the data path
                i <= 0;
            end

            st_load: begin
                // RTL operations in the data path
                max <= m[i]; // Load m[i] into max
                min <= m[i]; // Load m[i] into min
                i <= i + 1;  // Increment i

                // state transitions in the control unit
                state <= st_cmx; // Transit unconditionally to st_cmx
            end

            st_cmx: begin
                // RTL operations in the data path
                if (m[i] >= max) begin
                    max <= m[i];
                    i <= i + 1;
                end

                // state transitions in the control unit
                if (i != max_count && m[i] >= max) begin
                    state <= st_cmx;
                end
                if (m[i] < max) begin
                    state <= st_cmnf;
                end
                if (i == max_count && m[i] >= max) begin
                    state <= st_done;
                end
            end

            st_cmnf: begin
                // RTL operations in the data path
                if (m[i] < min) begin
                    min <= m[i];
                end
                i <= i + 1;

                // state transitions in the control unit
                if (i != max_count) begin
                    state <= st_cmn;
                end
                if (i == max_count) begin
                    state <= st_done;
                end
            end

            st_cmn: begin
                // RTL operations in the data path
                if (m[i] <= min) begin
                    min <= m[i];
                    i <= i + 1;
                end

                // state transitions in the control unit
                if (m[i] <= min && i != max_count) begin
                    state <= st_cmn;
                end
                if (m[i] > min) begin
                    state <= st_cmxf;
                end
                if (i == max_count && m[i] <= min) begin
                    state <= st_done;
                end
            end

            st_cmxf: begin
                // RTL operations in the data path
                if (m[i] > max) begin
                    max <= m[i];
                end
                i <= i + 1;

                // state transitions in the control unit
                if (i != max_count) begin
                    state <= st_cmx;
                end
                if (i == max_count) begin
                    state <= st_done;
                end
            end

            st_done: begin
                // state transitions in the control unit
                state <= st_ini; // Transit to st_ini unconditionally
            end
        endcase
    end
end

endmodule
