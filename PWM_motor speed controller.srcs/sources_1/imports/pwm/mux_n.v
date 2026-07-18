// =============================================================================
// mux_n.v — Parameterised N-to-1 Multiplexer
//
// Selects one WIDTH-bit input from N candidates.
// N must be a power of 2 (2, 4, 8, or 16). The inputs are packed into a
// single flat bus: d[WIDTH-1:0] is input 0, d[2*WIDTH-1:WIDTH] is input 1,
// and so on.
//
// Parameters:
//   WIDTH    — Data width of each input / output (bits). Default 4.
//   N        — Number of inputs. Must be 2, 4, 8, or 16. Default 4.
//   SEL_BITS — Width of the select signal. Must equal log2(N). Default 2.
//
// Ports:
//   d   — Concatenated inputs, total N*WIDTH bits; d[WIDTH-1:0] = input[0]
//   sel — Select index (0 … N-1)
//   y   — Selected WIDTH-bit output
//
// Reused by: Projects 2, 4, 5, 6 (and internally in seg_scan)
// =============================================================================
`timescale 1ns / 1ps

module mux_n #(
    parameter WIDTH    = 4,
    parameter N        = 4,
    parameter SEL_BITS = 2
)(
    input  wire [N*WIDTH-1:0]  d,
    input  wire [SEL_BITS-1:0] sel,
    output reg  [WIDTH-1:0]    y
);

    // Extract the selected WIDTH-bit slice from the packed input bus
    always @(*) begin
        y = d[sel*WIDTH +: WIDTH];
    end

endmodule
