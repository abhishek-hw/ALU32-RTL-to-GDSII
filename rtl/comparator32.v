`timescale 1ns/1ps

module comparator32 #(parameter width = 32) (
    input signed [width -1 : 0] a,b,
    input [1:0] sel,
    output reg [width-1 : 0]result);

always @(*) begin
    result = {width{1'b0}};
    case (sel)
	2'b00 : result = a > b;
	2'b01 : result = a < b;
	2'b10 : result = a == b;
	2'b11 : result = a != b;  
	default : result = {width{1'b0}};  
    endcase
end
endmodule
