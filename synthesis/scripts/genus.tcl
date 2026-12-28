set TOP alu32
set RTL_DIR /home/user/Documents/abhi/ALU/rtl
set REPORT_DIR /home/user/Documents/abhi/ALU/reports
set NETLIST_DIR /home/user/Documents/abhi/ALU/netlist

set_db init_lib_search_path {/home/install/FOUNDRY/digital/45nm/LIBS/lib/max}
set_db library {slow.lib}

read_hdl -sv \
    $RTL_DIR/add_sub32.v \
    $RTL_DIR/logic32.v \
    $RTL_DIR/comparator32.v \
    $RTL_DIR/shifter32.v \
    $RTL_DIR/alu32.v

elaborate $TOP

read_sdc /home/user/Documents/abhi/ALU/scripts/genus/constraints.sdc

check_design -unresolved

syn_generic
syn_map
syn_opt

report_area > $REPORT_DIR/area.rpt
report_timing > $REPORT_DIR/timing.rpt
report_power > $REPORT_DIR/power.rpt


write_hdl > $NETLIST_DIR/alu32_synth.v
write_sdc > $NETLIST_DIR/alu32_synth.sdc

gui_show
