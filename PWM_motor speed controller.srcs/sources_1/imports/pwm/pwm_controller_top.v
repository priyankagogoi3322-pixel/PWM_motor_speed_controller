// =============================================================================
// pwm_controller_top.v — PWM Controller Top-Level (Nexys A7-100T)
//
// Board I/O:
//   CLK100MHZ  (E3)   — 100 MHz system clock
//   SW[7:0]           — Duty cycle preset (binary 0–99) or upper 8 switches
//   SW[8]      (T8)   — Mode: 1 = switch preset, 0 = button adjust
//   BTNU       (M18)  — Increase duty (button mode)
//   BTND       (P18)  — Decrease duty (button mode)
//   JA[1]      (C17)  — PWM output (to LED or motor driver)
//   LD0        (H17)  — PWM output mirrored to on-board LED
//   CA–CG, DP, AN[7:0] — 7-segment display
// =============================================================================
`timescale 1ns / 1ps

module pwm_controller_top (
    input  wire       CLK100MHZ,
    input  wire [8:0] SW,        // SW[7:0]=duty preset, SW[8]=mode
    input  wire       BTNU,
    input  wire       BTND,
    output wire       JA1,       // PWM output pin
    output wire       LD0,       // on-board LED mirrors PWM
    output wire       CA, CB, CC, CD, CE, CF, CG, DP,
    output wire [7:0] AN
);

    // Debounce both buttons
    wire btn_up_clean, btn_dn_clean;
    debounce #(.STABLE_COUNT(3_000_000), .CNT_BITS(22)) u_deb_up (
        .clk(CLK100MHZ), .rst(1'b0), .btn_raw(BTNU), .btn_clean(btn_up_clean)
    );
    debounce #(.STABLE_COUNT(3_000_000), .CNT_BITS(22)) u_deb_dn (
        .clk(CLK100MHZ), .rst(1'b0), .btn_raw(BTND), .btn_clean(btn_dn_clean)
    );

    wire       pwm_out;
    wire [6:0] seg;
    wire [7:0] an;

    pwm_controller_core #(
        .PWM_DIV  (1000),
        .PWM_BITS (10),
        .SCAN_DIV (100_000),
        .SCAN_BITS(17)
    ) u_core (
        .clk     (CLK100MHZ),
        .rst     (1'b0),
        .sw      (SW[7:0]),
        .btn_up  (btn_up_clean),
        .btn_down(btn_dn_clean),
        .sw_mode (SW[8]),
        .pwm_out (pwm_out),
        .seg     (seg),
        .an      (an)
    );

    assign JA1 = pwm_out;
    assign LD0 = pwm_out;

    assign CG = seg[6]; assign CF = seg[5]; assign CE = seg[4];
    assign CD = seg[3]; assign CC = seg[2]; assign CB = seg[1];
    assign CA = seg[0]; assign DP = 1'b1;
    assign AN = an;

endmodule
