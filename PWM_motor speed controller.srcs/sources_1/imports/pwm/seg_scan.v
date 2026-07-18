// =============================================================================
// seg_scan.v — Multi-Digit 7-Segment Display Scanner
//
// Drives the Nexys A7-100T's 8-digit, time-multiplexed 7-segment display.
// Internally composed of clk_div + updown_cnt + mux_n + seg_decoder,
// demonstrating hierarchical block reuse.
//
// Architecture:
//   clk_div (SCAN_DIV)  →  scan_tick every SCAN_DIV cycles
//   updown_cnt (0–DIGITS-1) → cycles through digit positions
//   mux_n (8-way, 4-bit) → selects the active digit's nibble
//   seg_decoder          → converts nibble to 7-segment pattern
//
// Data bus convention (32-bit, 8 × 4-bit digits):
//   data[3:0]   = digit 0 (rightmost, driven by AN[0])
//   data[7:4]   = digit 1 (driven by AN[1])
//   ...
//   data[31:28] = digit 7 (leftmost, driven by AN[7])
//   Unused upper nibbles should be set to 4'hF (blanked by seg_decoder).
//
// Outputs use active-LOW convention (Nexys A7 common-anode display):
//   seg = 7-bit pattern, 0 = segment ON, 1 = segment OFF
//   an  = 8-bit anode, 0 = digit enabled, 1 = digit disabled
//
// Parameters:
//   DIGITS    — Number of active digits to scan (1–8). Default 4.
//   SCAN_DIV  — Clock cycles per digit time slot. Default 100_000
//               (1 ms per digit at 100 MHz → 250 Hz refresh for 4 digits).
//   DIV_BITS  — clk_div counter width. Must be >= log2(SCAN_DIV). Default 17.
//
// Ports:
//   clk    — System clock (100 MHz)
//   rst    — Synchronous active-high reset
//   data   — 32-bit packed digit data (4 bits per digit, digit 0 in LSBs)
//   dp     — Decimal-point enables, dp[i]=1 lights the point of digit i
//   seg    — 7-bit segment output {CG,CF,CE,CD,CC,CB,CA}, active-low
//   an     — 8-bit anode output AN[7:0], active-low
//
// Reused by: Projects 1–6
// =============================================================================
`timescale 1ns / 1ps

module seg_scan #(
    parameter DIGITS   = 4,
    parameter SCAN_DIV = 100_000,
    parameter DIV_BITS = 17
)(
    input  wire        clk,
    input  wire        rst,
    input  wire [31:0] data,
    input  wire [7:0]  dp,
    output reg  [6:0]  seg,
    output reg  [7:0]  an
);

    // -------------------------------------------------------------------------
    // Scan clock
    // -------------------------------------------------------------------------
    wire scan_tick;
    clk_div #(
        .DIVISOR (SCAN_DIV),
        .CNT_BITS(DIV_BITS)
    ) u_scan_clk (
        .clk  (clk),
        .rst  (rst),
        .tick (scan_tick)
    );

    // -------------------------------------------------------------------------
    // Digit position counter: 0 → DIGITS-1 → 0 → ...
    // -------------------------------------------------------------------------
    wire [2:0] scan_cnt;
    updown_cnt #(
        .WIDTH(3),
        .MAX  (DIGITS - 1)
    ) u_scan_cnt (
        .clk     (clk),
        .rst     (rst),
        .en      (scan_tick),
        .up      (1'b1),
        .load    (1'b0),
        .load_val(3'b000),
        .count   (scan_cnt),
        .at_max  (),
        .at_zero ()
    );

    // -------------------------------------------------------------------------
    // Digit data selector via mux_n (N=8, WIDTH=4)
    // -------------------------------------------------------------------------
    wire [3:0] cur_nib;
    mux_n #(
        .WIDTH   (4),
        .N       (8),
        .SEL_BITS(3)
    ) u_digit_mux (
        .d   (data),
        .sel (scan_cnt),
        .y   (cur_nib)
    );

    // -------------------------------------------------------------------------
    // 7-segment pattern for selected digit
    // -------------------------------------------------------------------------
    wire [6:0] cur_seg;
    seg_decoder u_seg_dec (
        .hex(cur_nib),
        .seg(cur_seg)
    );

    // -------------------------------------------------------------------------
    // Register outputs (prevents glitches during digit switching)
    // -------------------------------------------------------------------------
    always @(posedge clk) begin
        if (rst) begin
            seg <= 7'b1111111;
            an  <= 8'b11111111;
        end else if (scan_tick) begin
            // Segment pattern with decimal point override
            seg <= cur_seg | {1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};

            // Anode: pull current digit low, all others high
            // Decimal point: seg[7] is DP on Nexys A7 (appended separately in top)
            case (scan_cnt)
                3'd0: an <= 8'b11111110;
                3'd1: an <= 8'b11111101;
                3'd2: an <= 8'b11111011;
                3'd3: an <= 8'b11110111;
                3'd4: an <= 8'b11101111;
                3'd5: an <= 8'b11011111;
                3'd6: an <= 8'b10111111;
                3'd7: an <= 8'b01111111;
                default: an <= 8'b11111111;
            endcase
        end
    end

endmodule
