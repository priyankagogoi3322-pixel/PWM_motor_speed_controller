// =============================================================================
// clk_div.v — Frequency Divider / Tick Generator
//
// Generates a single-cycle HIGH pulse (tick) once every DIVISOR clock cycles.
// The tick can gate counter enables, trigger display refresh, set sample rates,
// and any other periodic event in the system.
//
// Parameters:
//   DIVISOR  — Number of clk cycles between ticks.
//              Default 100_000_000 → 1 Hz tick from 100 MHz system clock.
//   CNT_BITS — Counter register width. Must satisfy 2^CNT_BITS >= DIVISOR.
//              Default 27 supports DIVISOR up to 134,217,727 (covers 100 MHz).
//
// Ports:
//   clk   — System clock (100 MHz on Nexys A7)
//   rst   — Synchronous active-high reset
//   tick  — Single-cycle HIGH pulse at DIVISOR÷1 of the input clock rate
//
// Timing:
//   tick goes HIGH for exactly one clk cycle, then returns LOW.
//   First tick occurs DIVISOR cycles after rst deasserts.
//
// Reused by: All 6 projects
// =============================================================================
`timescale 1ns / 1ps

module clk_div #(
    parameter DIVISOR  = 100_000_000,
    parameter CNT_BITS = 27
)(
    input  wire clk,
    input  wire rst,
    output reg  tick
);

    reg [CNT_BITS-1:0] count;

    always @(posedge clk) begin
        if (rst) begin
            count <= {CNT_BITS{1'b0}};
            tick  <= 1'b0;
        end else if (count == DIVISOR - 1) begin
            count <= {CNT_BITS{1'b0}};
            tick  <= 1'b1;
        end else begin
            count <= count + 1'b1;
            tick  <= 1'b0;
        end
    end

endmodule
