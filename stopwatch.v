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

    reg  [5:0] q = 6'd0;       // State flip-flops (power-up value 0 for FPGA)
    wire [5:0] sum;            // Output of the adder (current state + en)
    wire [5:0] next_state;     // Value fed into the D-inputs of the flip-flops

    // Adder re-use: add "en" instead of a constant 1.
    //   en = 1 -> sum = q + 1 (counter runs)
    //   en = 0 -> sum = q + 0 (counter pauses / holds)
    assign sum = q + {5'b00000, en};

    // Modulo-60 wrap: when running and currently at 59, the next state is 0
    assign next_state = (en && (q == 6'd59)) ? 6'd0 : sum;

    // 6 D flip-flops with asynchronous reset
    always @(posedge clk, posedge rst) begin
        if (rst)
            q <= 6'd0;
        else
            q <= next_state;
    end

    assign state = q;

endmodule
