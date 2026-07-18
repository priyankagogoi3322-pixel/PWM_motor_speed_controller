// =============================================================================
// debounce.v — Button / Switch Glitch Filter
//
// Eliminates mechanical contact bounce on button/switch inputs.
// The output follows the input only after the input has been stable
// (unchanged) for STABLE_COUNT consecutive clock cycles (~30 ms at 100 MHz).
//
// A two-stage synchronizer is included to safely cross from the asynchronous
// button domain into the synchronous FPGA clock domain.
//
// Parameters:
//   STABLE_COUNT — Number of stable clk cycles before output updates.
//                  Default 3_000_000 = 30 ms at 100 MHz.
//   CNT_BITS     — Counter register width. Must satisfy 2^CNT_BITS >= STABLE_COUNT.
//                  Default 22 covers up to ~4 M cycles (40 ms at 100 MHz).
//
// Ports:
//   clk       — System clock
//   rst       — Synchronous active-high reset
//   btn_raw   — Raw (bouncy) button input from FPGA pin
//   btn_clean — Debounced, synchronised output
//
// Reused by: All 6 projects
// =============================================================================
`timescale 1ns / 1ps

module debounce #(
    parameter STABLE_COUNT = 3_000_000,
    parameter CNT_BITS     = 22
)(
    input  wire clk,
    input  wire rst,
    input  wire btn_raw,
    output reg  btn_clean
);

    // Two-stage synchroniser (prevents metastability)
    reg sync0, sync1;

    // Debounce counter and last stable value
    reg [CNT_BITS-1:0] cnt;
    reg                prev;

    always @(posedge clk) begin
        if (rst) begin
            sync0     <= 1'b0;
            sync1     <= 1'b0;
            cnt       <= {CNT_BITS{1'b0}};
            prev      <= 1'b0;
            btn_clean <= 1'b0;
        end else begin
            // Stage the synchroniser
            sync0 <= btn_raw;
            sync1 <= sync0;

            if (sync1 != prev) begin
                // Input changed — restart stability counter
                cnt  <= {CNT_BITS{1'b0}};
                prev <= sync1;
            end else if (cnt < STABLE_COUNT - 1) begin
                // Still counting toward stable threshold
                cnt <= cnt + 1'b1;
            end else begin
                // Input has been stable long enough — pass it through
                btn_clean <= sync1;
            end
        end
    end

endmodule
