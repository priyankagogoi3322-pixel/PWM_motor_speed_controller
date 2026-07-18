## =============================================================================
## pwm_controller.xdc — Constraints for pwm_controller_top (Nexys A7-100T)
##
## Target: xc7a100tcsg324-1
## =============================================================================

## --- Clock ---
set_property PACKAGE_PIN E3 [get_ports {CLK100MHZ}]
set_property IOSTANDARD LVCMOS33 [get_ports {CLK100MHZ}]
create_clock -period 10.000 -name sys_clk_pin -waveform {0.000 5.000} [get_ports {CLK100MHZ}]

## --- Switches: SW[7:0] = duty preset, SW[8] = mode ---
set_property PACKAGE_PIN J15 [get_ports {SW[0]}]
set_property PACKAGE_PIN L16 [get_ports {SW[1]}]
set_property PACKAGE_PIN M13 [get_ports {SW[2]}]
set_property PACKAGE_PIN R15 [get_ports {SW[3]}]
set_property PACKAGE_PIN R17 [get_ports {SW[4]}]
set_property PACKAGE_PIN T18 [get_ports {SW[5]}]
set_property PACKAGE_PIN U18 [get_ports {SW[6]}]
set_property PACKAGE_PIN R13 [get_ports {SW[7]}]
set_property PACKAGE_PIN T8  [get_ports {SW[8]}]
set_property IOSTANDARD LVCMOS33 [get_ports {SW[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {SW[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {SW[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {SW[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {SW[4]}]
set_property IOSTANDARD LVCMOS33 [get_ports {SW[5]}]
set_property IOSTANDARD LVCMOS33 [get_ports {SW[6]}]
set_property IOSTANDARD LVCMOS33 [get_ports {SW[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports {SW[8]}]

## --- Buttons ---
set_property PACKAGE_PIN M18 [get_ports {BTNU}]
set_property PACKAGE_PIN P18 [get_ports {BTND}]
set_property IOSTANDARD LVCMOS33 [get_ports {BTNU}]
set_property IOSTANDARD LVCMOS33 [get_ports {BTND}]

## --- PWM Output: Pmod JA pin 1 ---
set_property PACKAGE_PIN C17 [get_ports {JA1}]
set_property IOSTANDARD LVCMOS33 [get_ports {JA1}]

## --- LED: LD0 mirrors PWM output ---
set_property PACKAGE_PIN H17 [get_ports {LD0}]
set_property IOSTANDARD LVCMOS33 [get_ports {LD0}]

## --- 7-Segment Display: Cathodes ---
set_property PACKAGE_PIN T10 [get_ports {CA}]
set_property PACKAGE_PIN R10 [get_ports {CB}]
set_property PACKAGE_PIN K16 [get_ports {CC}]
set_property PACKAGE_PIN K13 [get_ports {CD}]
set_property PACKAGE_PIN P15 [get_ports {CE}]
set_property PACKAGE_PIN T11 [get_ports {CF}]
set_property PACKAGE_PIN L18 [get_ports {CG}]
set_property PACKAGE_PIN H15 [get_ports {DP}]
set_property IOSTANDARD LVCMOS33 [get_ports {CA}]
set_property IOSTANDARD LVCMOS33 [get_ports {CB}]
set_property IOSTANDARD LVCMOS33 [get_ports {CC}]
set_property IOSTANDARD LVCMOS33 [get_ports {CD}]
set_property IOSTANDARD LVCMOS33 [get_ports {CE}]
set_property IOSTANDARD LVCMOS33 [get_ports {CF}]
set_property IOSTANDARD LVCMOS33 [get_ports {CG}]
set_property IOSTANDARD LVCMOS33 [get_ports {DP}]

## --- 7-Segment Display: Anodes ---
set_property PACKAGE_PIN J17 [get_ports {AN[0]}]
set_property PACKAGE_PIN J18 [get_ports {AN[1]}]
set_property PACKAGE_PIN T9  [get_ports {AN[2]}]
set_property PACKAGE_PIN J14 [get_ports {AN[3]}]
set_property PACKAGE_PIN P14 [get_ports {AN[4]}]
set_property PACKAGE_PIN T14 [get_ports {AN[5]}]
set_property PACKAGE_PIN K2  [get_ports {AN[6]}]
set_property PACKAGE_PIN U13 [get_ports {AN[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports {AN[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {AN[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {AN[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {AN[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {AN[4]}]
set_property IOSTANDARD LVCMOS33 [get_ports {AN[5]}]
set_property IOSTANDARD LVCMOS33 [get_ports {AN[6]}]
set_property IOSTANDARD LVCMOS33 [get_ports {AN[7]}]

set_false_path -from [get_ports {SW[*]}]
set_false_path -from [get_ports {BTNU}]
set_false_path -from [get_ports {BTND}]
