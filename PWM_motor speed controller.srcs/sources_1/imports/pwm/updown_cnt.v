// =============================================================================
// updown_cnt.v — Synchronous Up/Down Counter with Rollover
//
// Counts UP or DOWN by 1 on each clock where `en` is HIGH.
// Rolls over: MAX → 0 going up, 0 → MAX going down.
// Synchronous parallel load: when `load` is HIGH (takes priority over count).
//
// Key teaching use: cascade mod-10 instances for BCD digit chains
//   (set MAX=9 for a decade counter; carry out on at_max when going up).
//
// Parameters:
//   WIDTH — Counter bit-width. Default 4 (covers 0–15; use 4 for BCD digits).
//   MAX   — Rollover value (inclusive). Counter wraps at this point.
//           Default 9 → decade (BCD) counter.
//
// Ports:
//   clk      — System clock
//   rst      — Synchronous active-high reset (clears count to 0)
//   en       — Count enable (HIGH to count)
//   up       — Direction: 1 = up, 0 = down
//   load     — Synchronous parallel load (overrides en)
//   load_val — Value to load when load=1
//   count    — Current counter value
//   at_max   — HIGH when count == MAX (useful for carry/rollover detection)
//   at_zero  — HIGH when count == 0  (useful for borrow detection)
//
// Reused by: Projects 2, 3, 4, 5, 6 (and internally in pwm_gen, seg_scan)
// =============================================================================
`timescale 1ns / 1ps

module updown_cnt #(
    parameter WIDTH = 4,
    parameter MAX   = 9
)(
    input  wire             clk,
    input  wire             rst,
    input  wire             en,
    input  wire             up,
    input  wire             load,
    input  wire [WIDTH-1:0] load_val,
    output reg  [WIDTH-1:0] count,
    output wire             at_max,
    output wire             at_zero
);

    assign at_max  = (count == MAX[WIDTH-1:0]);
    assign at_zero = (count == {WIDTH{1'b0}});

    always @(posedge clk) begin
        if (rst) begin
            count <= {WIDTH{1'b0}};
        end else if (load) begin
            count <= load_val;
        end else if (en) begin
            if (up) begin
                count <= at_max ? {WIDTH{1'b0}} : count + 1'b1;
            end else begin
                count <= at_zero ? MAX[WIDTH-1:0] : count - 1'b1;
            end
        end
    end

endmodule
