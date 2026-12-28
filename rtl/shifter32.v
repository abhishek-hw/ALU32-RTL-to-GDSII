`timescale 1ns/1ps

module shifter32 #(parameter width = 32) (
    input signed [width -1 :0] a,
    input sel,
    output reg [width - 1:0] result);

always @(*) begin
    result = {width{1'b0}};
    if(sel == 0) result = a >> 1;
    else result = a << 1;
end 
endmodule
