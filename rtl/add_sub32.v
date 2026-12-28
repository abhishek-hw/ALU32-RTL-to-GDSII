`timescale 1ns/1ps

module add_sub32 #(parameter width = 32) (
    input signed [width -1 :0] a,b,
    input sub,
    output reg signed [width - 1:0] result,
    output reg carry,overflow);

reg temp;
reg signed [width - 1:0] B;

always @(*) begin
    B = b;
    temp = 1'b0;
    carry = 1'b0;
    overflow = 1'b0;
    result = {width{1'b0}};

    if(sub) B = b ^ {width{sub}};
    
    {temp, result} = a + B + sub;
    carry = temp;
 
    if(sub) begin
        if(a[width-1] == 1'b1 && b[width-1] == 1'b0 && result[width-1] == 1'b0 || 
            a[width-1] == 1'b0 && b[width-1] == 1'b1 && result[width-1] == 1'b1)
                overflow = 1'b1;	
    end
    else begin
        if(a[width-1] == 1'b1 && b[width-1] == 1'b1 && result[width-1] == 1'b0 || 
            a[width-1] == 1'b0 && b[width-1] == 1'b0 && result[width-1] == 1'b1)
	        overflow = 1'b1;		
    end
end
endmodule 
