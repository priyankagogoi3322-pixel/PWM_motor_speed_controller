// =============================================================================
// pwm_gen.v — PWM Generator (0–99% duty cycle)
//
// Generates a pulse-width modulated output with duty cycle 0–99%.
// Internally composed of clk_div + updown_cnt + mag_compare, demonstrating
// hierarchical block reuse.
//
// Architecture:
//   clk_div (PWM_DIV)  →  tick every PWM_DIV cycles
//   updown_cnt (0–99)  →  PWM counter increments on each tick
//   mag_compare        →  pwm_out = (count < duty)
//
// PWM frequency = CLK_FREQ / (PWM_DIV × 100)
//   Default: 100 MHz / (1000 × 100) = 1 kHz switching frequency
//
// Duty cycle:
//   duty = 0  → pwm_out always LOW  (0%)
//   duty = 50 → pwm_out HIGH for counts 0–49 out of 0–99 (50%)
//   duty = 99 → pwm_out HIGH for counts 0–98 out of 0–99 (99%)
//
// Parameters:
//   WIDTH    — Duty cycle input width (bits). Default 7 (covers 0–99).
//   PWM_DIV  — Clock division for each count step. Default 1000
//              (1 μs per step at 100 MHz → 100 μs period → ~10 kHz).
//   DIV_BITS — Counter width for clk_div inside. Must be >= log2(PWM_DIV).
//              Default 10 covers PWM_DIV up to 1023.
//
// Ports:
//   clk     — System clock
//   rst     — Synchronous active-high reset
//   duty    — Duty cycle 0–99 (unsigned, binary)
//   pwm_out — PWM output (HIGH fraction = duty/100)
//
// Reused by: Project 2 (PWM motor-speed / LED-brightness controller)
// =============================================================================
`timescale 1ns / 1ps

module pwm_gen #(
    parameter WIDTH    = 7,
    parameter PWM_DIV  = 1000,
    parameter DIV_BITS = 10
)(
    input  wire             clk,
    input  wire             rst,
    input  wire [WIDTH-1:0] duty,
    output wire             pwm_out
);

    // PWM timing tick (1 tick per count step)
    wire pwm_tick;
    clk_div #(
        .DIVISOR (PWM_DIV),
        .CNT_BITS(DIV_BITS)
    ) u_clk_div (
        .clk  (clk),
        .rst  (rst),
        .tick (pwm_tick)
    );

    // PWM counter: 0 to 99, incrementing on each tick
    wire [6:0] pwm_cnt;
    updown_cnt #(
        .WIDTH(7),
        .MAX  (99)
    ) u_cnt (
        .clk     (clk),
        .rst     (rst),
        .en      (pwm_tick),
        .up      (1'b1),
        .load    (1'b0),
        .load_val(7'd0),
        .count   (pwm_cnt),
        .at_max  (),
        .at_zero ()
    );

    // PWM output: HIGH when count < duty
    mag_compare #(
        .WIDTH(7)
    ) u_cmp (
        .a      (pwm_cnt),
        .b      (duty[6:0]),
        .a_eq_b (),
        .a_gt_b (),
        .a_lt_b (pwm_out)
    );

endmodule
