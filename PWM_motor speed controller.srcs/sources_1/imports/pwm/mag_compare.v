// =============================================================================
// mag_compare.v — Magnitude Comparator
//
// Purely combinational unsigned magnitude comparator.
// Produces three mutually exclusive (in steady state) status flags.
//
// Parameters:
//   WIDTH — Bit-width of both operands. Default 8.
//
// Ports:
//   a     — First unsigned operand
//   b     — Second unsigned operand
//   a_eq_b — HIGH when a == b
//   a_gt_b — HIGH when a >  b (unsigned)
//   a_lt_b — HIGH when a <  b (unsigned)
//
// Reused by: Projects 1, 3, 4, 6 (and internally in pwm_gen)
// =============================================================================
`timescale 1ns / 1ps

module mag_compare #(
    parameter WIDTH = 8
)(
    input  wire [WIDTH-1:0] a,
    input  wire [WIDTH-1:0] b,
    output wire             a_eq_b,
    output wire             a_gt_b,
    output wire             a_lt_b
);

    assign a_eq_b = (a == b);
    assign a_gt_b = (a >  b);
    assign a_lt_b = (a <  b);

endmodule
