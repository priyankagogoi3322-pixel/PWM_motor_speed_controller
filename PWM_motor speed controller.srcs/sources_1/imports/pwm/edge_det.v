// =============================================================================
// edge_det.v — Rising / Falling Edge Detector
//
// Converts a level signal into a single-cycle pulse on each edge transition.
// Implements a two-flip-flop shift register; the XOR relationship between the
// two stages detects transitions without combinational feedback.
//
// Rising  edge: sig goes 0→1 — one HIGH cycle on `rising`
// Falling edge: sig goes 1→0 — one HIGH cycle on `falling`
//
// Ports:
//   clk     — System clock
//   rst     — Synchronous active-high reset
//   sig     — Input signal (should already be synchronised / debounced)
//   rising  — Single-cycle HIGH pulse on rising edge of sig
//   falling — Single-cycle HIGH pulse on falling edge of sig
//
// Timing:
//   Pulses appear one clock cycle after the edge on `sig`.
//
// Reused by: All 6 projects
// =============================================================================
`timescale 1ns / 1ps

module edge_det (
    input  wire clk,
    input  wire rst,
    input  wire sig,
    output wire rising,
    output wire falling
);

    reg d0, d1;

    always @(posedge clk) begin
        if (rst) begin
            d0 <= 1'b0;
            d1 <= 1'b0;
        end else begin
            d0 <= sig;
            d1 <= d0;
        end
    end

    // d0 is current (1-cycle delayed), d1 is previous
    assign rising  =  d0 & ~d1;
    assign falling = ~d0 &  d1;

endmodule
