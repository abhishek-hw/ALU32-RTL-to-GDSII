`timescale 1ns/1ps

module tb;
parameter width = 32;

reg signed [width-1:0] a,b;
reg [3:0] operation;
reg clk;
wire signed [width-1:0] result;
wire carry,zero,overflow,negative;

alu32 dut(.a(a), .b(b), .operation(operation), .clk(clk),
	.result(result), .carry(carry), .negative(negative),
	.zero(zero), .overflow(overflow) );

always #5 clk <= ~clk;
initial 
    begin
	clk = 1'b0;
	a = 32'd100; b = 32'd50; operation = 4'b0000;
	#10; a = -32'sd100; b = 32'd50; operation = 4'b0000;
	#10; a = -32'sd50; b = -32'sd20; operation = 4'b0000;
	repeat(100) begin
	    #10;
	    a = $random; b = $random; operation = $random & 4'hf;
	end
	#10;
	$finish;
    end
endmodule
