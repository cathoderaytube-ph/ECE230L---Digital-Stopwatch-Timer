module dff(
    input d,
    input clk,
    input rst,
    output reg q
);
    
initial begin
    q <= 1'b0;
end
    
always @(posedge clk, posedge rst) begin
    if (rst)
        q <= 0;
    else
        q <= d;
    end
        
endmodule
