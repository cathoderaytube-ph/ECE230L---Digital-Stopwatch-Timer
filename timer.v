//Timer: Mod-60 downcounter with synchronous load
// Priority: rst (async) > load (sync) > en
// - load = 1 : counter takes load_value on the next rising clock edge
// - en   = 1 : counter decrements by 1 each clock edge, stops (holds) at 0
// - en   = 0 : counter holds its value
module timer(
    input clk,
    input rst,
    input en,               //Enables or Disables clock
    input load,             //If load=1, load the counter with "load_value"
    input [5:0] load_value, //Value to load into counter register. Counter will then start counting from this value
    output [5:0] state     //6-bits to represent the highest number 59
);

    wire [5:0]count;
    reg [5:0]d;
    
    // inputs for the flipflops
    assign count[0] = ~state[0];
    assign count[1] = state[1] ^ ~ state[0];
    assign count[2] = state[2] ^ (~state[0] & ~state[1]);
    assign count[3] = state[3] ^ (~state[1] & ~state[0] & ~state[2]);
    assign count[4] = state[4] ^ (~state[1] & ~state[0] & ~state[2] & ~ state[3]);
    assign count[5] = state[5] ^ (~state[1] & ~state[0] & ~state[2] & ~ state[3] & ~state[4]);
    
    //instantiate for dff
    dff ff0 (.d(d[0]), .clk(clk), .rst(rst), .q(state[0]));
    dff ff1 (.d(d[1]), .clk(clk), .rst(rst), .q(state[1]));
    dff ff2 (.d(d[2]), .clk(clk), .rst(rst), .q(state[2]));
    dff ff3 (.d(d[3]), .clk(clk), .rst(rst), .q(state[3]));
    dff ff4 (.d(d[4]), .clk(clk), .rst(rst), .q(state[4]));
    dff ff5 (.d(d[5]), .clk(clk), .rst(rst), .q(state[5]));
    
    // If load selected, dff input is loaded with "load_value"
    always @ (*)
    if(load)
        d = load_value;
    // Else, dff input is connected to count logic
    else if(en) begin
        if (state == 6'd0) 
            d = 6'd0;
        else
            d = count;
    end
    else
        d = state;

endmodule
