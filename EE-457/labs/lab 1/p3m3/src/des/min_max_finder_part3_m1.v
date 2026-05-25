// EE457 RTL Exercises
// min_max_finder_part3_M3.v (Part 3 method 3 (compared to method 1) uses a flag and merges CMx and CMxF and also CMn and CMnF)
// Written by Gandhi Puvvada
// June 5, 2010, 
// Given an array of 16 unsigned 8-bit numbers, we need to find the maximum and the minimum number
 

`timescale 1 ns / 100 ps

module min_max_finder_part3_m3 (
    max,
    min,
    start,
    clk,
    reset,
    qi,
    ql,
    qcmx,
    qcmn,
    qd
);

input start;
input clk;
input reset;
output [7:0] max;
output [7:0] min;
output qi;
output ql;
output qcmx;
output qcmn;
output qd;

reg [7:0] m [0:15];

reg [4:0] state;
// EE457 RTL Exercises
// min_max_finder_part3_m3.v (Part 3 method 3 uses a flag and merges cmx/cmxF and cmn/cmnF)
// Written by Gandhi Puvvada
// June 5, 2010
// Given an array of 16 unsigned 8-bit numbers, we need to find the maximum and minimum number

`timescale 1 ns / 100 ps

module min_max_finder_part3_m3 (
    max,
    min,
    start,
    clk,
    reset,
    qi,
    ql,
    qcmx,
    qcmn,
    qd
);

input start;
input clk;
input reset;
output [7:0] max;
output [7:0] min;
output qi;
output ql;
output qcmx;
output qcmn;
output qd;

reg [7:0] m [0:15];

reg [4:0] state;
reg flag; // The flag is special to M3 and M4 of Part 3
reg [7:0] max;
reg [7:0] min;
reg [3:0] i;

localparam
    st_ini = 5'b00001, // "Initial" state
    st_load = 5'b00010, // "Load Max and Min with 1st Element" state
    st_cmx = 5'b00100, // "Compare each number with Max and Update Max if needed" state
    st_cmn = 5'b01000, // "Compare each number with Min and Update Min if needed" state
    st_done = 5'b10000; // "Done finding Min and Max" state

localparam max_count = 4'd15;

assign {qd, qcmn, qcmx, ql, qi} = state;

always @(posedge clk, posedge reset) begin : cu_n_du
    if (reset) begin
        state <= st_ini;
        i <= 4'bxxxx; // to avoid recirculating mux controlled by reset
        max <= 8'bxxxxxxxx;
        min <= 8'bxxxxxxxx;
        flag <= 1'bx;
    end else begin
        case (state)
            st_ini: begin
                i <= 0;
                flag <= 0;

                if (start)
                    state <= st_load;
            end

            st_load: begin
                max <= m[i]; // Load m[i] into max
                min <= m[i]; // Load m[i] into min
                i <= i + 1; // Increment i
                state <= st_cmx; // Transit unconditionally to the st_cmx state
            end

            st_cmx: begin
                // RTL operations in the data path
                if (m[i] >= max) begin
                    max <= m[i];
                    i <= i + 1;
                    flag <= 0;
                end else begin
                    if (flag == 1) begin
                        flag <= 0;
                        i <= i + 1;
                    end else begin
                        flag <= 1;
                    end
                end

                // state transitions in the control unit
                if (i != max_count && (m[i] >= max || flag == 1)) begin
                    state <= st_cmx;
                end
                if (m[i] < max && flag == 0) begin
                    state <= st_cmn;
                end
                if (i == max_count && (m[i] >= max || flag == 1)) begin
                    state <= st_done;
                end
            end

            st_cmn: begin
                // RTL operations in the data path
                if (m[i] <= min) begin
                    min <= m[i];
                    i <= i + 1;
                    flag <= 0;
                end else begin
                    if (flag == 1) begin
                        flag <= 0;
                        i <= i + 1;
                    end else begin
                        flag <= 1;
                    end
                end

                // state transitions in the control unit
                if (i != max_count && (m[i] <= min || flag == 1)) begin
                    state <= st_cmn;
                end
                if (m[i] > min && flag == 0) begin
                    state <= state <= st_cmx;
                end
                if (i == max_count && (m[i] <= min || flag == 1)) begin
                    state <= st_done;
                end
            end

            st_done: begin
                // state transitions in the control unit
                state <= st_ini; // Transit to st_ini state unconditionally
            end
        endcase
    end
end

endmodule
                    

                    
