`timescale 1ns/1ps

module tb_and2;

reg a;
reg b;
wire y;

and2 dut (
    .a(a),
    .b(b),
    .y(y)
);

initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, tb_and2);

    $display("time a b | y");
    $monitor("%4t %b %b | %b", $time, a, b, y);

    a = 0; b = 0; #10;
    a = 0; b = 1; #10;
    a = 1; b = 0; #10;
    a = 1; b = 1; #10;

    $finish;
end

endmodule