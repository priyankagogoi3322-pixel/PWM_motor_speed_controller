// =============================================================================
// pwm_controller_core.v — PWM Controller Core
//
// Variable duty-cycle PWM (0–99%) for LED dimming or motor speed control.
// Duty cycle controlled by 8 switches (binary 0–99) or two buttons (±1).
// Display shows current duty % on 2 seven-segment digits.
//
// Architecture:
//   switches [7:0] / buttons → mux_n (select source) → duty register
//   duty register → pwm_gen → pwm_out
//   duty register → BCD extraction → seg_scan (2-digit display)
//
// Parameters:
//   PWM_DIV    — Period per count step (default 1000 → 1 kHz PWM at 100 MHz)
//   PWM_BITS   — Counter bits for pwm_gen's internal clk_div
//   SCAN_DIV   — Display refresh period per digit
//   SCAN_BITS  — Counter bits for seg_scan's internal clk_div
// =============================================================================
`timescale 1ns / 1ps

module pwm_controller_core #(
    parameter PWM_DIV  = 1000,
    parameter PWM_BITS = 10,
    parameter SCAN_DIV = 100_000,
    parameter SCAN_BITS = 17
)(
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] sw,        // duty preset (binary, clamped to 0–99)
    input  wire       btn_up,    // debounced up button (clean level)
    input  wire       btn_down,  // debounced down button (clean level)
    input  wire       sw_mode,   // 1 = switch preset mode, 0 = button mode
    output wire       pwm_out,
    output wire [6:0] seg,
    output wire [7:0] an
);

    // -------------------------------------------------------------------------
    // Edge-detect buttons (single-cycle pulses)
    // -------------------------------------------------------------------------
    wire up_pulse, dn_pulse;
    edge_det u_up (.clk(clk), .rst(rst), .sig(btn_up),   .rising(up_pulse), .falling());
    edge_det u_dn (.clk(clk), .rst(rst), .sig(btn_down), .rising(dn_pulse), .falling());

    // -------------------------------------------------------------------------
    // Duty register (binary, 0–99)
    // In switch mode: clamp switch value to 99
    // In button mode: increment/decrement with saturation at 0 and 99
    // -------------------------------------------------------------------------
    reg [6:0] duty_reg;

    // Clamp switch input to 0–99 using mag_compare
    wire [6:0] sw_clamped;
    wire sw_over99;
    mag_compare #(.WIDTH(7)) u_sw_cmp (
        .a(sw[6:0]), .b(7'd99),
        .a_eq_b(), .a_gt_b(sw_over99), .a_lt_b()
    );
    assign sw_clamped = sw_over99 ? 7'd99 : sw[6:0];

    // Select source via mux_n (2-to-1, WIDTH=7)
    wire [6:0] duty_src;
    mux_n #(.WIDTH(7), .N(2), .SEL_BITS(1)) u_src_mux (
        .d({duty_reg, sw_clamped}),  // sel=0: switch, sel=1: button mode
        .sel(sw_mode),
        .y(duty_src)
    );

    always @(posedge clk) begin
        if (rst) begin
            duty_reg <= 7'd0;
        end else begin
            if (sw_mode) begin
                // Switch preset mode: load immediately
                duty_reg <= sw_clamped;
            end else begin
                // Button mode: increment/decrement with bounds
                if (up_pulse && duty_reg < 7'd99)
                    duty_reg <= duty_reg + 7'd1;
                else if (dn_pulse && duty_reg > 7'd0)
                    duty_reg <= duty_reg - 7'd1;
            end
        end
    end

    // -------------------------------------------------------------------------
    // PWM generator
    // -------------------------------------------------------------------------
    pwm_gen #(.WIDTH(7), .PWM_DIV(PWM_DIV), .DIV_BITS(PWM_BITS)) u_pwm (
        .clk(clk), .rst(rst), .duty(duty_reg), .pwm_out(pwm_out)
    );

    // -------------------------------------------------------------------------
    // BCD extraction for display (synthesizable / and % for 0–99 range)
    // tens = duty_reg / 10, units = duty_reg % 10
    // -------------------------------------------------------------------------
    wire [3:0] disp_tens  = duty_reg / 10;
    wire [3:0] disp_units = duty_reg % 10;

    // -------------------------------------------------------------------------
    // 2-digit display (AN[1:0] = rightmost two digits)
    // -------------------------------------------------------------------------
    seg_scan #(.DIGITS(2), .SCAN_DIV(SCAN_DIV), .DIV_BITS(SCAN_BITS)) u_display (
        .clk(clk), .rst(rst),
        .data({24'hFFFFFF, disp_tens, disp_units}),
        .dp(8'h00),
        .seg(seg), .an(an)
    );

endmodule
