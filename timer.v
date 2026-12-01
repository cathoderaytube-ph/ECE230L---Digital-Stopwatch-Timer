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

    reg  [5:0] q = 6'd0;       // State flip-flops (power-up value 0 for FPGA)
    wire [5:0] dec;            // q - 1, built from bit-toggle logic
    wire [5:0] count_next;     // Next value while running (saturates at 0)
    wire [5:0] d;              // Value fed into the D-inputs of the flip-flops
    wire       is_zero;        // High when the counter has reached 0

    // Down-count logic (see Appendix 2): bit i toggles when all lower bits are 0.
    // XOR with 1 inverts a bit, XOR with 0 keeps it.
    assign dec[0] = ~q[0];                                        // toggles every cycle
    assign dec[1] = q[1] ^ (~q[0]);                               // toggles when q[0]   = 0
    assign dec[2] = q[2] ^ (~q[0] & ~q[1]);                       // toggles when q[1:0] = 0
    assign dec[3] = q[3] ^ (~q[0] & ~q[1] & ~q[2]);               // toggles when q[2:0] = 0
    assign dec[4] = q[4] ^ (~q[0] & ~q[1] & ~q[2] & ~q[3]);       // toggles when q[3:0] = 0
    assign dec[5] = q[5] ^ (~q[0] & ~q[1] & ~q[2] & ~q[3] & ~q[4]); // toggles when q[4:0] = 0

    // Stop at 0 instead of wrapping around to 63
    assign is_zero    = (q == 6'd0);
    assign count_next = is_zero ? 6'd0 : dec;

    // Nested muxes set the priority: load first, then en (run/pause)
    assign d = load ? load_value :
               en   ? count_next :
                      q;

    // 6 D flip-flops with asynchronous reset
    always @(posedge clk, posedge rst) begin
        if (rst)
            q <= 6'd0;
        else
            q <= d;
    end

    assign state = q;

endmodule
