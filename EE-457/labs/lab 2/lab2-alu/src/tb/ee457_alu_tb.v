`timescale 1ns / 1ps

////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer:
//
// Create Date:   15:00:26 04/06/2010
// Design Name:   ee457_scpu_tb
// Project Name:  ee457_scpu
// Target Device:  
// Tool versions:  
// Description: 
//
// Verilog Testbench for module: ee457_smcpu
//
// Dependencies:
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
////////////////////////////////////////////////////////////////////////////////

module ee457_alu_tb;

	// UUT Inputs
	reg [63:0] opa;
    reg [63:0] opb;
    reg [5:0] func;
    reg [1:0] mode; // 00 = 64-bit, 01 = 32-bit, 10 = 16-bit, 11 = 8-bit
    wire [63:0] res;
    wire uov;
    wire sov;
    wire zero;
    wire cout;
	
	reg clk;
	reg rst;
	integer i;

	localparam OP_LW = 6'b100011;
	localparam OP_SW = 6'b101011;
	localparam OP_RTYPE = 6'b000000;
	localparam OP_BEQ = 6'b000100;
	localparam OP_BNE = 6'b000101;
	localparam OP_JMP = 6'b000010;
	localparam OP_ADDI = 6'b001000;
	localparam OP_JAL = 6'b000011;
	localparam FUNC_ADD = 6'b100000;
	localparam FUNC_SUB = 6'b100010;
	localparam FUNC_AND = 6'b100100;
	localparam FUNC_OR  = 6'b100101;
	localparam FUNC_XOR = 6'b100110;
	localparam FUNC_NOR = 6'b100111;
	localparam FUNC_SLT = 6'b101010;
	localparam FUNC_SLL = 6'b000000;
	localparam FUNC_SRL = 6'b000010;
	localparam FUNC_SRA = 6'b000011;
	localparam FUNC_JR  = 6'b001000;
	localparam MODE_64 = 2'b00;
	localparam MODE_32 = 2'b01;
	localparam MODE_16 = 2'b10;
	localparam MODE_8  = 2'b11;

	// Instantiate the Unit Under Test (UUT)
	ee457_alu uut (
		.opa_in(opa),
		.opb_in(opb),
		.func_in(func),
		.mode_in(mode), // 00 = 64-bit, 01 = 32-bit, 10 = 16-bit, 11 = 8-bit
		.res(res),
		.uov(uov),
		.sov(sov),
		.zero(zero),
		.cout(cout),
		.clk(clk),
		.rst(rst));


  	always #5 clk = ~clk;
	
	initial begin
		$dumpfile("dump.vcd");
		$dumpvars(0, ee457_alu_tb);
		// Initialize Inputs
		clk = 0;
		rst = 1;
		i = 1;
		#26;
		rst = 0;
		// ====================================================================
		// While registers are positive edge triggered, 
		// we'll update the inputs and check the outputs on the negative edge
		// ====================================================================
		wait(!clk);
	
		// Test 1: ADD 64
		opa = 64'hffffffffffffffff;
		opb = 64'h0000000000000001;
		func = FUNC_ADD;
		mode = MODE_64;
		wait(clk);
		wait(!clk);
		i=i+1;

		// Check test 1
		if(res != 64'h0000000000000000)
			$display("Test 1 failed: ADD 64");
		else
			$display("Test 1 passed: ADD 64");

		// Test 2: ADD 32
		opa = 64'hffffffffffffffff;
		opb = 64'h0000000100000001;
		func = FUNC_ADD;
		mode = MODE_32;
		wait(clk);
		wait(!clk);
		i=i+1;

		// Check test 2
		if(res != 64'h0000000000000000)
			$display("Test 2 failed: ADD 32");
		else
			$display("Test 2 passed: ADD 32");

		// Test 3: ADD 16
		opa = 64'hffffffffffffffff;
		opb = 64'h0001000100010001;
		func = FUNC_ADD;
		mode = MODE_16;
		wait(clk);
		wait(!clk);
		i=i+1;

		// Check test 3
		if(res != 64'h0000000000000000)
			$display("Test 3 failed: ADD 16");
		else
			$display("Test 3 passed: ADD 16");

		// Test 4: ADD 8
		opa = 64'hffffffffffffffff;
		opb = 64'h0101010101010101;
		func = FUNC_ADD;
		mode = MODE_8;
		wait(clk);
		wait(!clk);
		i=i+1;

		// Check test 4
		if(res != 64'h0000000000000000)
			$display("Test 4 failed: ADD 8");
		else
			$display("Test 4 passed: ADD 8");

		// Test 5: SUB 64
		opa = 64'h0000000000000000;
		opb = 64'h0000000000000001;
		func = FUNC_SUB;
		mode = MODE_64;
		wait(clk);
		wait(!clk);
		i=i+1;

		// Check test 5
		if(res != 64'hffffffffffffffff)
			$display("Test 5 failed: SUB 64");
		else
			$display("Test 5 passed: SUB 64");

		// Test 6: SUB 32
		opa = 64'h0000000000000000;
		opb = 64'h0000000100000001;
		func = FUNC_SUB;
		mode = MODE_32;
		wait(clk);
		wait(!clk);
		i=i+1;

		// Check test 6
		if(res != 64'hffffffffffffffff)
			$display("Test 6 failed: SUB 32");
		else
			$display("Test 6 passed: SUB 32");

		// Test 7: SUB 16
		opa = 64'h0000000000000000;
		opb = 64'h0001000100010001;
		func = FUNC_SUB;
		mode = MODE_16;
		wait(clk);
		wait(!clk);
		i=i+1;

		// Check test 7
		if(res != 64'hffffffffffffffff)
			$display("Test 7 failed: SUB 16");
		else
			$display("Test 7 passed: SUB 16");

		// Test 8: SUB 8
		opa = 64'h0000000000000000;
		opb = 64'h0101010101010101;
		func = FUNC_SUB;
		mode = MODE_8;
		wait(clk);
		wait(!clk);
		i=i+1;

		// Check test 8
		if(res != 64'hffffffffffffffff)
			$display("Test 8 failed: SUB 8");
		else
			$display("Test 8 passed: SUB 8");


		// Test 9: SOV/UOV 1
		opa = 64'h0000000000000001;
		opb = 64'h7fffffffffffffff;
		func = FUNC_ADD;
		mode = MODE_64;
		wait(clk);
		wait(!clk);
		i=i+1;

		// Check test 9
		if(sov != 1'b1)
			$display("Test 9 failed: SOV 1");
		else
			$display("Test 9 passed: SOV 1");
		if(uov != 1'b0)
			$display("Test 9 failed: UOV 1");
		else
			$display("Test 9 passed: UOV 1");

		// Test 10: SOV/UOV 2
		opa = 64'h8000000000000000;
		opb = 64'hffffffffffffffff;
		func = FUNC_ADD;
		mode = MODE_64;
		wait(clk);
		wait(!clk);
		i=i+1;

		// Check test 10
		if(sov != 1'b1)
			$display("Test 10 failed: SOV 2");
		else
			$display("Test 10 passed: SOV 2");
		if(uov != 1'b1)
			$display("Test 10 failed: UOV 2");
		else
			$display("Test 10 passed: UOV 2");

		// Test 11: SOV/UOV 3
		opa = 64'h8000000000000001;
		opb = 64'hffffffffffffffff;
		func = FUNC_ADD;
		mode = MODE_64;
		wait(clk);
		wait(!clk);
		i=i+1;

		// Check test 11
		if(sov != 1'b0)
			$display("Test 11 failed: SOV 3");
		else
			$display("Test 11 passed: SOV 3");
		if(uov != 1'b1)
			$display("Test 11 failed: UOV 3");
		else
			$display("Test 11 passed: UOV 3");

		// Test 12: SOV/UOV 4
		opa = 64'h0000000000000001;
		opb = 64'h7ffffffffffffffe;
		func = FUNC_ADD;
		mode = MODE_64;
		wait(clk);
		wait(!clk);
		i=i+1;

		// Check test 12
		if(sov != 1'b0)
			$display("Test 12 failed: SOV 4");
		else
			$display("Test 12 passed: SOV 4");
		if(uov != 1'b0)
			$display("Test 12 failed: UOV 4");
		else
			$display("Test 12 passed: UOV 4");

		// Test 13: SOV/UOV/SLT 5
		opa = 64'h8000000000000000;
		opb = 64'h0000000000000001;
		func = FUNC_SLT;
		mode = MODE_64;
		wait(clk);
		wait(!clk);
		i=i+1;

		// Check test 13
		if(sov != 1'b1)
			$display("Test 13 failed: SOV 5");
		else
			$display("Test 13 passed: SOV 5");
		if(uov != 1'b0)
			$display("Test 13 failed: UOV 5");
		else
			$display("Test 13 passed: UOV 5");
		if(res != 64'h0000000000000001)
			$display("Test 13 failed: SLT 5");
		else
			$display("Test 13 passed: SLT 5");

		// Test 14: SOV/UOV/SLT 6
		opa = 64'h8000000000000001;
		opb = 64'h0000000000000001;
		func = FUNC_SLT;
		mode = MODE_64;
		wait(clk);
		wait(!clk);
		i=i+1;

		// Check test 14
		if(sov != 1'b0)
			$display("Test 14 failed: SOV 6");
		else
			$display("Test 14 passed: SOV 6");
		if(uov != 1'b0)
			$display("Test 14 failed: UOV 6");
		else
			$display("Test 14 passed: UOV 6");
		if(res != 64'h0000000000000001)
			$display("Test 14 failed: SLT 6");
		else
			$display("Test 14 passed: SLT 6");

		// Test 15: SOV/UOV/SLT 7
		opa = 64'h7fffffffffffffff;
		opb = 64'hffffffffffffffff;
		func = FUNC_SLT;
		mode = MODE_64;
		wait(clk);
		wait(!clk);
		i=i+1;

		// Check test 15
		if(sov != 1'b1)
			$display("Test 15 failed: SOV 7");
		else
			$display("Test 15 passed: SOV 7");
		if(uov != 1'b1)
			$display("Test 15 failed: UOV 7");
		else
			$display("Test 15 passed: UOV 7");
		if(res != 64'h0000000000000000)
			$display("Test 15 failed: SLT 7");
		else
			$display("Test 15 passed: SLT 7");

		// Test 16: SOV/UOV/SLT 8
		opa = 64'h8000000000000000;
		opb = 64'h0000000000000001;
		func = FUNC_SLT;
		mode = MODE_64;
		wait(clk);
		wait(!clk);
		i=i+1;

		// Check test 16
		if(sov != 1'b1)
			$display("Test 16 failed: SOV 8");
		else
			$display("Test 16 passed: SOV 8");
		if(uov != 1'b0)
			$display("Test 16 failed: UOV 8");
		else
			$display("Test 16 passed: UOV 8");
		if(res != 64'h0000000000000001)
			$display("Test 16 failed: SLT 8");
		else
			$display("Test 16 passed: SLT 8");

		// Test 17: SOV/UOV 9
		opa = 64'hffffffffffffffff;
		opb = 64'h0000000000000001;
		func = FUNC_ADD;
		mode = MODE_64;
		wait(clk);
		wait(!clk);
		i=i+1;

		// Check test 17
		if(sov != 1'b0)
			$display("Test 17 failed: SOV 9");
		else
			$display("Test 17 passed: SOV 9");
		if(uov != 1'b1)
			$display("Test 17 failed: UOV 9");
		else
			$display("Test 17 passed: UOV 9");

		// Test 18: SOV/UOV/SLT 10
		opa = 64'h0000000000000000;
		opb = 64'h0000000000000001;
		func = FUNC_SLT;
		mode = MODE_64;
		wait(clk);
		wait(!clk);
		i=i+1;

		// Check test 18
		if(sov != 1'b0)
			$display("Test 18 failed: SOV 10");
		else
			$display("Test 18 passed: SOV 10");
		if(uov != 1'b1)
			$display("Test 18 failed: UOV 10");
		else
			$display("Test 18 passed: UOV 10");
		if(res != 64'h0000000000000001)
			$display("Test 18 failed: SLT 10");
		else
			$display("Test 18 passed: SLT 10");

		// MY OWN TESTS
		// Test 19: SLT Test For Equal Values 11
		opa = 64'h0000000000000001;
		opb = 64'h0000000000000001;
		func = FUNC_SLT;
		mode = MODE_64;
		wait(clk);
		wait(!clk);
		i=i+1;

		//	Check test 19
		if(res != 64'h0000000000000000)
			$display("Test 19 failed: SLT 11");
		else
			$display("Test 19 passed: SLT 11");
		

		// Add stimulus here
		$stop();
	end
      
endmodule



