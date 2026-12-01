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

    // Adder re-use: add "en" instead of a constant 1.
    //   en = 1 -> sum = state + 1 (counter runs)
    //   en = 0 -> sum = state + 0 (counter pauses / holds)
    assign sum = state + {5'b00000, en};

    // Modulo-60 wrap: when running and currently at 59, the next state is 0
    assign next_state = (en && (state == 6'd59)) ? 6'd0 : sum;

    // State register: 6 D flip-flops
    dff ff0 (.d(next_state[0]), .clk(clk), .rst(rst), .q(state[0]));
    dff ff1 (.d(next_state[1]), .clk(clk), .rst(rst), .q(state[1]));
    dff ff2 (.d(next_state[2]), .clk(clk), .rst(rst), .q(state[2]));
    dff ff3 (.d(next_state[3]), .clk(clk), .rst(rst), .q(state[3]));
    dff ff4 (.d(next_state[4]), .clk(clk), .rst(rst), .q(state[4]));
    dff ff5 (.d(next_state[5]), .clk(clk), .rst(rst), .q(state[5]));

endmodule
