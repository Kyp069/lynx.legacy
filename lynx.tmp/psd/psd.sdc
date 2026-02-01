derive_pll_clocks
derive_clock_uncertainty

create_clock -name clock50 -period 20.000 [get_ports {clock50}]
create_clock -name spiCk -period 41.666 [get_ports spiCk]

set_clock_groups -asynchronous \
	-group [get_clocks clock50] \
	-group [get_clocks spiCk] \
	-group [get_clocks pll|altpll_component|auto_generated|pll1|clk[0]]

set_false_path -from {ear*}
set_false_path -from {dram*}
set_false_path -from {spiSs3}
set_false_path -from {spiSsIo}
set_false_path -from {spiMosi}

set_false_path -to   {sync*}
set_false_path -to   {rgb*}
set_false_path -to   {i2s*}
set_false_path -to   {dram*}
set_false_path -to   {spiMiso}
set_false_path -to   {led*}
