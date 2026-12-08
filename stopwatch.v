//StopWatch: Modulo-60 Counter
// - Counts 0 -> 59 -> 0 on each rising clock edge while en = 1
// - Holds its value while en = 0
// - Asynchronous active-high reset clears the count to 0
module stopwatch(
    input clk,
    input rst,
    input en,
    output [5:0] state     //6-bits to represent the highest number 59
);

    wire [5:0] sum;            // Output of the adder (current state + en)
    wire [5:0] next_state;     // Value fed into the D-inputs of the flip-flops
    wire [5:0] cout;           // Wire for connecting adders
    wire countrst;             // Wire for reset

    // Modulo-60 wrap: when running and currently at 59, the next state is 0
    assign next_state = (en && (state == 6'd59)) ? 6'd0 : sum;
    assign countrst = rst | (next_state[0] & ~next_state[1] & next_state[2] & next_state[3] & next_state[4] & next_state[5]);

    // State register: 6 D flip-flops
    dff ff0 (.d(next_state[0]), .clk(clk), .rst(countrst), .q(state[0]));
    dff ff1 (.d(next_state[1]), .clk(clk), .rst(countrst), .q(state[1]));
    dff ff2 (.d(next_state[2]), .clk(clk), .rst(countrst), .q(state[2]));
    dff ff3 (.d(next_state[3]), .clk(clk), .rst(countrst), .q(state[3]));
    dff ff4 (.d(next_state[4]), .clk(clk), .rst(countrst), .q(state[4]));
    dff ff5 (.d(next_state[5]), .clk(clk), .rst(countrst), .q(state[5]));
    
    // Assign for full adder
    assign sum = state;
    
    // Adder use "en" instead of a constant 1.
    //   en = 1 -> sum = state + 1 (counter runs)
    //   en = 0 -> sum = state + 0 (counter pauses / holds)
    full_adder fa0(.A(sum[0]), .B(1'b0), .Cin(en), .Y(next_state[0]), .Cout(cout[0]));
    full_adder fa1(.A(sum[1]), .B(1'b0), .Cin(cout[0]), .Y(next_state[1]), .Cout(cout[1]));
    full_adder fa2(.A(sum[2]), .B(1'b0), .Cin(cout[1]), .Y(next_state[2]), .Cout(cout[2]));
    full_adder fa3(.A(sum[3]), .B(1'b0), .Cin(cout[2]), .Y(next_state[3]), .Cout(cout[3]));
    full_adder fa4(.A(sum[4]), .B(1'b0), .Cin(cout[3]), .Y(next_state[4]), .Cout(cout[4]));
    full_adder fa5(.A(sum[5]), .B(1'b0), .Cin(cout[4]), .Y(next_state[5]), .Cout(cout[5]));

endmodule
