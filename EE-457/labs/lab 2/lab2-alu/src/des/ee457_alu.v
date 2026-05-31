`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    11:50:53 01/05/2010 
// Design Name: 
// Module Name:    ee457_alu
// Project Name: 
// Target Devices: 
// Tool versions: 
// Description: 
//		FUNC[5:0] =>
//         00 hex => shift left logical (opa = shift amount, opb = shift data)
//         02 hex => shift right logical (opa = shift amount, opb = shift data)
//         03 hex => shift right arithmetic (opa = shift amount, opb = shift data)
//         20 hex => add 
//         22 hex => sub (opa - opb)
//         24 hex => and
//         25 hex => or
//         26 hex => xor
//         27 hex => nor
//		   2a hex => slt
//         2b hex => sltu
//		UOV  => Unsigned overflow flag for arith. ops., 0 for shift & logical ops.
//		SOV  => Signed overflow flag for arith. ops., 0 for shift & logical ops.
// Dependencies: 
//
// Revision: 
// Revision 0.01 - File Created
// Additional Comments: 
//
//////////////////////////////////////////////////////////////////////////////////
module ee457_alu(
    input [63:0]    opa_in,
    input [63:0]    opb_in,
    input [5:0]     func_in,
    input [1:0]     mode_in, // 00 = 64-bit, 01 = 32-bit, 10 = 16-bit, 11 = 8-bit
    output [63:0]   res,
    output reg      uov,
    output reg      sov,
    output          cout,
    output          zero,
    input           clk,
    input           rst
    );

    reg [64:0] arith_res;
    wire [63:0] slt_res;

    reg [63:0]    opa;
    reg [63:0]    opb;
    reg [5:0]     func;
    reg [1:0]     mode; // 00 = 64-bit, 01 = 32-bit, 10 = 16-bit, 11 = 8-bit

    reg [63:0] res_fb;
    reg cin;
    reg [63:0] opb_int;
    reg [8:0]  opa_temp;
    reg [8:0]  opb_temp;
    reg mycout, mycin;
    reg [7:0]  propagate;

    wire slt_flag;
    wire signed [31:0] opb_signed;
    // Use these for decoding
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
    integer i;
    
    // Input register process
    always @(posedge clk)
    begin
        if (rst)
        begin
            opa <= 0;
            opb <= 0;
            func <= 0;
            mode <= 0;
        end
        else
        begin
            opa <= opa_in;
            opb <= opb_in;
            func <= func_in;
            mode <= mode_in;
        end
    end

    // Arithmetic operation pre-process
    always @(opb, func)
    begin
        // Sub && SLT
        if (func == FUNC_SUB || func == FUNC_SLT)
            begin
            opb_int <= ~opb;
            cin <= 1;			
            end
        // Add
        else
            begin
            opb_int <= opb;			
            cin <= 0;
            end
    end

    // ========== @todo:  TO BE COMPLETED BY YOU ============
    // Complete the propagate logic below.  If a propagate bit
    // is set to 1, the carry-out of the previous 8-bit addition
    // is passed to the next 8-bit addition.  If it is 0, the
    // carry to the next 8-bit addition is an appropriate constant.
    // Note: that propagate[0] is for the initial carry-in.
    // ======================================================
    always @*
    begin   
        propagate = {8'b00000000};
        // Set the propagate bits based on the mode    
        case (mode)
            2'b00: begin // 64-bit
                propagate = /* changeme */ {8'b11111111};
            end
            2'b01: begin // 32-bit
                propagate = /* changeme */ {8'b11101111};
            end
            2'b10: begin // 16-bit
                propagate = /* changeme */ {8'b10101011};
            end
            2'b11: begin // 8-bit
                propagate = /* changeme */ {8'b00000001};
            end
        endcase
    end

    // Adder process
    always @* 
    begin
        mycout = cin;
        for (i = 0; i < 8; i = i + 1)
        begin
            // to get the carry-out of each 8-bits we make a 9-bit value
            opa_temp = {1'b0, opa[i*8+7 -: 8]};
            opb_temp = {1'b0, opb_int[i*8+7 -: 8]};
            if(propagate[i] == 1) 
                mycin = mycout;
            else
                begin
                // ========== @todo:  TO BE COMPLETED BY YOU ============
                // Set the carry-in for the next 8-bit addition to an
                // appropriate bit.
                // ======================================================
                mycin = /* changeme */ cin;
                end
            // Perform the next 8-bit addition with the 9-th output 
            // being the carry-out
            {mycout, arith_res[i*8+7 -: 8]} = opa_temp + opb_temp + mycin;
        end
        arith_res[64] = mycout;
    end

    // opb_signed is of signed type for SRA and >>> operator
    assign opb_signed = opb;

    // Result generation process
    always @(opa, opb, arith_res, slt_flag, opb_signed, func)
    begin
        // Shift left logical
        if (func == FUNC_SLL)
            res_fb <= opb << opa;
        // Shift right logical
        else if (func == FUNC_SRL)
            res_fb <= opb >> opa;
        // Shift right arithmetic
        else if (func == FUNC_SRA)
            res_fb <= opb_signed >>> opa;
        // AND
        else if (func == FUNC_AND)
            res_fb <= opa & opb;
        // OR
        else if (func == FUNC_OR)
            res_fb <= opa | opb;
        // XOR
        else if (func == FUNC_XOR)
            res_fb <= opa ^ opb;
        // NOR
        else if (func == FUNC_NOR) 
            res_fb <= ~(opa | opb);
        // SLT
        else if (func == FUNC_SLT)
            res_fb <= {63'b0, slt_flag};
        // Arithmetic result
        else
            res_fb <= arith_res[63:0];
    end

    // ========== @todo:  TO BE COMPLETED BY YOU ============
    // Complete the logic for the flags:
    //   the unsigned overflow (uov) and
    //   the signed overflow (sov) 
    //  in the always block below
    // ======================================================
    // Output flag generation process
    always @*
    begin
        // Default values for Shift and Logical ops
        uov <= 0;
        sov <= 0;

        // Add 
        if (func == FUNC_ADD)
            begin
            uov <= /* changeme */ arith_res[64];
            sov <= /* changeme */ !(opa[63] ^ opb[63]) & (arith_res[63] ^ opa[63]);
            end
        // Sub 
        else if (func == FUNC_SUB || func == FUNC_SLT)
            begin
            uov <= /* changeme */ ~arith_res[64];
            sov <= /* changeme */ !(opa[63] ^ opb_int[63]) & (arith_res[63] ^ opa[63]);
            end		
    end
    
    // ========== @todo:  TO BE COMPLETED BY YOU ============
    // Change the logic for slt_flag below
    // slt_flag = 1 if result of subtraction indicates A < B, 
    //            0 otherwise
    // Be sure to take overflow into account 
    //            (Note: SLT assumes signed operands)
    // ======================================================
    assign slt_flag = /* changeme */ $signed(opa) < $signed(opb); 

    assign res = res_fb;
    assign zero = (res == 64'b0) ? 1 : 0;
    assign cout = arith_res[64];
    
endmodule

