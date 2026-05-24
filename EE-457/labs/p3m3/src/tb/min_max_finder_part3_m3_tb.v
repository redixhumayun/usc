// EE457 RTL Exercises
// min_max_finder_part3_m3_tb.v (improved)(Part 3 method 3 uses a flag and merges cmx and cmn phases)
// Written by Gandhi Puvvada
// June 4, 2010, 9/18/2012
// Earlier to 9/18/2012, we used a testbench which did not show difference between M1 and M2
// (similarly between M3 and M4). We added 6 tests to show the difference.
// Given an array of 16 unsigned 8-bit numbers, we need to find the maximum and the minimum number

`timescale 1 ns / 100 ps

module min_max_finder_part3_m3_tb;

wire [7:0] max_tb;
wire [7:0] min_tb;
reg start_tb, clk_tb, reset_tb;
wire qi_tb, ql_tb, qcmx_tb, qcmn_tb, qd_tb;

reg [4*8:1] state_string, last_uut_state_string;

integer clk_cnt, file_results;
reg [3:0] test_number = 0;
reg [127:0] m_tb;
wire [7:0] m_of_i;

localparam clk_period = 20;

initial begin : vcd_dump
	$dumpfile("sim/min_max_finder_part3_m3.vcd");
	$dumpvars(0);
end

min_max_finder_part3_m3 uut (
	max_tb,
	min_tb,
	start_tb,
	clk_tb,
	reset_tb,
	qi_tb,
	ql_tb,
	qcmx_tb,
	qcmn_tb,
	qd_tb
);

assign m_of_i = {uut.m[uut.i]};

always @(*) begin
	case ({qi_tb, ql_tb, qcmx_tb, qcmn_tb, qd_tb})
		5'b10000: state_string = "INI ";
		5'b01000: state_string = "LOAD";
		5'b00100: state_string = "CMx";
		5'b00010: state_string = "CMn";
		5'b00001: state_string = "DONE";
		default: state_string = "UNKN";
	endcase
end

initial begin : clk_generator
	clk_tb = 0;
	forever begin
		#(clk_period / 2) clk_tb = ~clk_tb;
	end
end

initial begin : reset_generator
	reset_tb = 1;
	#(2 * clk_period) reset_tb = 0;
end

initial begin : clk_counter
	clk_cnt = 0;
	#(0.6 * clk_period);
	forever begin
		#(clk_period) clk_cnt <= clk_cnt + 1;
	end
end

initial begin : stimulus
	file_results = $fopen("output_results_part3_M3.txt", "w");
	test_number = 0;
	m_tb = 128'h00_00_00_00_00_00_00_00_00_00_00_00_00_00_00_00;
	memory_initialization(m_tb);
	start_tb = 0;

	wait (!reset_tb);
	@(posedge clk_tb);
	$fdisplay(file_results, " ");
	$fdisplay(file_results, "File name: output_results_part3_M3.txt");
	$fdisplay(file_results, " ");

	// test #1 begin
	m_tb = 128'hF5_84_02_02_99_02_85_F4_F4_23_83_90_F4_64_9A_3B;
	test_number = test_number + 1;
	run_test(m_tb, test_number);

	// test #2 begin
	m_tb = 128'h01_B9_39_53_09_09_73_91_A9_A9_29_31_31_31_56_93;
	test_number = test_number + 1;
	run_test(m_tb, test_number);

	// test #3 begin
	m_tb = 128'h1E_DE_1F_DD_20_DC_21_CB_32_BA_43_A9_54_98_76_87;
	test_number = test_number + 1;
	run_test(m_tb, test_number);

	// test #4 begin
	m_tb = 128'h85_09_39_53_20_68_73_91_62_38_29_59_60_38_00_FF;
	test_number = test_number + 1;
	run_test(m_tb, test_number);

	// test #5 begin
	m_tb = 128'h82_81_80_7F_7E_7D_7C_7B_7A_79_78_77_76_75_74_73;
	test_number = test_number + 1;
	run_test(m_tb, test_number);

	// test #6 begin
	m_tb = 128'h73_74_75_76_77_78_79_7A_7B_7C_7D_7E_7F_80_81_82;
	test_number = test_number + 1;
	run_test(m_tb, test_number);

	// test #7 begin
	m_tb = 128'h79_75_76_76_77_78_79_7A_82_81_80_7F_7B_7C_7C_7B;
	test_number = test_number + 1;
	run_test(m_tb, test_number);

	// test #8 begin
	m_tb = 128'h23_81_80_7F_7E_7E_7C_7B_73_74_75_76_77_77_79_7A;
	test_number = test_number + 1;
	run_test(m_tb, test_number);

	// test #9 begin
	m_tb = 128'hA0_A2_92_80_82_72_60_62_52_40_42_32_20_22_12_02;
	test_number = test_number + 1;
	run_test(m_tb, test_number);

	// test #10 begin
	m_tb = 128'h5F_5E_6E_7F_7E_8E_9F_9E_AE_BF_BE_CE_DF_DE_EE_FE;
	test_number = test_number + 1;
	run_test(m_tb, test_number);

	// test #11 begin
	m_tb = 128'h21_32_31_41_D1_C0_C1_B1_51_62_61_71_A1_90_91_81;
	test_number = test_number + 1;
	run_test(m_tb, test_number);

	// test #12 begin
	m_tb = 128'hF5_F1_11_21_31_E1_D1_C1_41_51_61_71_B1_A1_91_81;
	test_number = test_number + 1;
	run_test(m_tb, test_number);

	// test #13 begin
	m_tb = 128'h47_46_51_56_A0_A6_A1_96_62_61_66_71_90_91_86_81;
	test_number = test_number + 1;
	run_test(m_tb, test_number);

	// test #14 begin
	m_tb = 128'hA6_46_51_56_61_A6_A1_96_91_61_66_71_81_91_86_81;
	test_number = test_number + 1;
	run_test(m_tb, test_number);

	$fdisplay(file_results, "All tests concluded.");
	$fclose(file_results);
	$display("\n All tests concluded. Inspect the text file output_results_part3_M3.txt. \n Current Clock Count = %0d ", clk_cnt);

	$finish();
	// $stop;  // break in simulation. Enter interactive simulation mode
end

task memory_initialization;
	input [127:0] m_local_tb;
	integer i, j;
	begin
		for (i = 0; i <= 15; i = i + 1) begin
			for (j = 0; j <= 7; j = j + 1) begin
				uut.m[i][j] = m_local_tb[(i * 8) + j];
			end
		end
	end
endtask

task run_test;
	input [127:0] m_16x8_tb;
	input [7:0] test_numb;
	integer start_clock_count, clocks_taken;
	begin
		@(posedge clk_tb);
		#2;
		memory_initialization(m_16x8_tb);
		start_tb = 1;
		@(posedge clk_tb);
		#5;
		start_tb = 0;
		start_clock_count = clk_cnt;
		wait (qd_tb);
		#5;
		clocks_taken = clk_cnt - start_clock_count;

		if (qd_tb == 1) begin
			$fdisplay(file_results, "Test number  %d: Max: %d decimal = %h hex   and   Min: %d decimal = %h hex.", test_numb, max_tb, max_tb, min_tb, min_tb);
			$display("Test number %d: Max: %d decimal = %h hex   and   Min: %d decimal = %h hex", test_numb, max_tb, max_tb, min_tb, min_tb);
			$fdisplay(file_results, "    Design entered DONE state from  %s .", last_uut_state_string);
			$display("    Design entered DONE state from  %s .", last_uut_state_string);
		end

		$fdisplay(file_results, "           Clocks taken for this test = %0d. \n", clocks_taken);
		$display("           Clocks taken for this test = %0d. \n", clocks_taken);
		#4;
	end
endtask

always @(negedge clk_tb)
	if (uut.qd != 1)
		last_uut_state_string <= state_string;

endmodule

