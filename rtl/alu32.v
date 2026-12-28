`timescale 1ns/1ps

module alu32 #(parameter width = 32) (
    input signed [width-1:0] a,b,
    input [3:0] operation,
    input clk,
    output reg signed [width-1:0] result,
    output reg carry,overflow,zero,negative);

wire signed [width-1:0] add_sub_result;
wire signed [width-1:0] logic_result;
wire signed [width-1:0] comparator_result;
wire signed [width-1:0] shifter_result;
wire carry_add;
wire overflow_add;

add_sub32 U1(a, b, operation[0], add_sub_result, carry_add, overflow_add);
logic32 U2(a, b, operation[2:0], logic_result);
comparator32 U3(a, b, operation[1:0], comparator_result);
shifter32 U4(a, operation[0], shifter_result);

always @(negedge clk) begin
    result = {width{1'b0}};
    carry = 1'b0;
    overflow = 1'b0;
    zero = 1'b0;
    negative = 1'b0;

    case (operation)
	4'b0000 : begin
		    result = add_sub_result;
		    carry = carry_add;
		    overflow = overflow_add;
		end
	4'b0001 : begin
		    result = add_sub_result;
		    carry = carry_add;
		    overflow = overflow_add;
		end
	4'b0010 : result = logic_result;
	4'b0011 : result = logic_result;
	4'b0100 : result = logic_result;
	4'b0101 : result = logic_result;
	4'b0110 : result = logic_result;
	4'b0111 : result = logic_result;
	4'b1000 : result = logic_result;
	4'b1001 : result = logic_result;
	4'b1010 : result = comparator_result;
	4'b1011 : result = comparator_result;
	4'b1100 : result = comparator_result;
	4'b1101 : result = comparator_result;
	4'b1110 : result = shifter_result;
	4'b1111 : result = shifter_result;
	default : result = {width{1'b0}};
    endcase

    zero = (result == {width{1'b0}});
    negative = result[31];
end
endmodule
