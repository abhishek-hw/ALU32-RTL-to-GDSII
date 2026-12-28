`timescale 1ns/1ps

module logic32 #(parameter width = 32) (
    input [width -1 :0] a,b,
    input [2:0] sel,
    output reg [width - 1:0] result);

always @(*) begin
    result = {width{1'b0}};
    case (sel)
	3'b000 : result = a & b;
	3'b001 : result = a | b;
	3'b010 : result = a ^ b;
	3'b011 : result = ~ a;
	3'b100 : result = ~(a & b);
	3'b101 : result = ~(a | b);
	3'b110 : result = ~(a ^ b);
	3'b111 : result = a;
	default : result = {width{1'b0}};
    endcase
end
endmodule

