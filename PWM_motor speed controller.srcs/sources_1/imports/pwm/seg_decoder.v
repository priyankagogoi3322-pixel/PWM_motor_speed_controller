// =============================================================================
// seg_decoder.v — 7-Segment Display Decoder
//
// Converts a 4-bit hex value (0–F) into the 7-segment drive pattern for the
// Nexys A7-100T common-anode display.
//
// Output bit ordering matches the Digilent Nexys A7 pin names:
//   seg[6] → CG (middle segment)
//   seg[5] → CF (upper-left)
//   seg[4] → CE (lower-left)
//   seg[3] → CD (bottom)
//   seg[2] → CC (lower-right)
//   seg[1] → CB (upper-right)
//   seg[0] → CA (top)
//
// ACTIVE LOW: drive 0 to illuminate a segment, 1 to extinguish it.
//
// Ports:
//   hex — 4-bit input value (0x0 – 0xF)
//   seg — 7-bit active-low segment pattern {CG,CF,CE,CD,CC,CB,CA}
//
// Reused by: Projects 1–6 (via seg_scan)
// =============================================================================
`timescale 1ns / 1ps

module seg_decoder (
    input  wire [3:0] hex,
    output reg  [6:0] seg
);

    // Active-LOW encoding: 0 = segment ON, 1 = segment OFF
    // Bit order: {CG, CF, CE, CD, CC, CB, CA}
    always @(*) begin
        case (hex)
            4'h0: seg = 7'b1000000; // 0: A B C D E F on,  G off
            4'h1: seg = 7'b1111001; // 1: B C on
            4'h2: seg = 7'b0100100; // 2: A B D E G on
            4'h3: seg = 7'b0110000; // 3: A B C D G on
            4'h4: seg = 7'b0011001; // 4: B C F G on
            4'h5: seg = 7'b0010010; // 5: A C D F G on
            4'h6: seg = 7'b0000010; // 6: A C D E F G on
            4'h7: seg = 7'b1111000; // 7: A B C on
            4'h8: seg = 7'b0000000; // 8: all on
            4'h9: seg = 7'b0010000; // 9: A B C D F G on
            4'hA: seg = 7'b0001000; // A: A B C E F G on
            4'hB: seg = 7'b0000011; // b: C D E F G on
            4'hC: seg = 7'b1000110; // C: A D E F on
            4'hD: seg = 7'b0100001; // d: B C D E G on
            4'hE: seg = 7'b0000110; // E: A D E F G on
            4'hF: seg = 7'b1111111; // blank (all segments OFF — used for unused digits)
            default: seg = 7'b1111111;
        endcase
    end

endmodule
