set_property PACKAGE_PIN AE12 [get_ports led]
set_property PACKAGE_PIN AF12 [get_ports rst_n]
set_property PACKAGE_PIN AE5 [get_ports sys_clk_p]

create_clock -period 5.000 -name sys_clk_p -waveform {0.000 2.500} [get_ports sys_clk_p]
