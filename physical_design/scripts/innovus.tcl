# ============================================================
# ALU32 - GPDK45
# Innovus 21.15
# RTL -> Synthesized Netlist -> GDSII
# ============================================================

set TOP alu32

set NETLIST_DIR ../netlist
set SCRIPT_DIR ../scripts
set REPORT_DIR ../reports
set OUTPUT_DIR ../output

file mkdir $REPORT_DIR
file mkdir $OUTPUT_DIR


# ============================================================
# 1. TECHNOLOGY / LEF
# ============================================================

set TECH_LEF \
    /home/install/FOUNDRY/digital/45nm/dig/lef/gsclib045_tech.lef

set CELL_LEF \
    /home/install/FOUNDRY/digital/45nm/dig/lef/gsclib045_macro.lef


# ============================================================
# 2. NETLIST
# ============================================================

set NETLIST \
    $NETLIST_DIR/alu32_synth.v


# ============================================================
# 3. MMMC
# ============================================================

set MMMC_FILE \
    $SCRIPT_DIR/mmmc.tcl


# ============================================================
# 4. INITIALIZATION
# ============================================================

set init_lef_file [list \
    $TECH_LEF \
    $CELL_LEF \
]

set init_verilog $NETLIST

set init_mmmc_file $MMMC_FILE

set init_top_cell $TOP

set init_pwr_net VDD
set init_gnd_net VSS


# Automatically generate required vias where possible
setGenerateViaMode -auto true


# ============================================================
# 5. INIT DESIGN
# ============================================================

init_design


# ============================================================
# 6. BASIC CHECK
# ============================================================

checkDesign -all > $REPORT_DIR/01_checkDesign.rpt

check_timing > $REPORT_DIR/02_initial_timing_check.rpt

report_clocks > $REPORT_DIR/03_clocks.rpt


# ============================================================
# 7. FLOORPLAN
# ============================================================

# Aspect ratio = 1.0
# Utilization = 60%
# Core margins = 10 um

floorPlan -r 1.0 0.60 10 10 10 10


saveDesign $OUTPUT_DIR/01_floorplan.enc


# ============================================================
# 8. IO PIN PLACEMENT
# ============================================================

# Allow Innovus to place IO pins automatically
setPlaceMode -place_global_place_io_pins true

placeDesign -noPrePlaceOpt


# ============================================================
# 9. GLOBAL POWER CONNECTION
# ============================================================

globalNetConnect VDD \
    -type pgpin \
    -pin VDD \
    -inst *

globalNetConnect VSS \
    -type pgpin \
    -pin VSS \
    -inst *


# ============================================================
# 10. POWER RING
# ============================================================

addRing \
    -nets {VDD VSS} \
    -type core_rings \
    -follow core \
    -layer {top M5 bottom M5 left M4 right M4} \
    -width 2 \
    -spacing 2 \
    -offset 2


# ============================================================
# 11. POWER STRIPES
# ============================================================

addStripe \
    -nets {VDD VSS} \
    -layer M6 \
    -direction vertical \
    -width 2 \
    -spacing 2 \
    -set_to_set_distance 30


# ============================================================
# 12. SPECIAL ROUTING
# ============================================================

# Connect:
# VDD/VSS standard-cell pins
# -> power rails
# -> power stripes
# -> power rings
#
# This step also creates the required PG vias.

sroute \
    -connect {corePin} \
    -nets {VDD VSS}


# Check power connectivity

verifyConnectivity \
    -type special \
    > $REPORT_DIR/04_pg_connectivity.rpt


saveDesign $OUTPUT_DIR/02_powerplan.enc


# ============================================================
# 13. STANDARD CELL PLACEMENT
# ============================================================

placeDesign


# ============================================================
# 14. PRE-CTS OPTIMIZATION
# ============================================================

optDesign -preCTS


# ============================================================
# 15. PRE-CTS CHECKS
# ============================================================

report_timing \
    -late \
    -max_paths 10 \
    > $REPORT_DIR/05_preCTS_setup.rpt

report_timing \
    -early \
    -max_paths 10 \
    > $REPORT_DIR/06_preCTS_hold.rpt

report_area \
    > $REPORT_DIR/07_preCTS_area.rpt

reportCongestion \
    > $REPORT_DIR/08_preCTS_congestion.rpt

check_timing \
    > $REPORT_DIR/09_preCTS_check_timing.rpt


saveDesign $OUTPUT_DIR/03_preCTS.enc


# ============================================================
# 16. CLOCK TREE SYNTHESIS
# ============================================================

create_ccopt_clock_tree_spec

ccopt_design


# ============================================================
# 17. POST-CTS OPTIMIZATION
# ============================================================

optDesign -postCTS


# ============================================================
# 18. POST-CTS TIMING
# ============================================================

report_timing \
    -late \
    -max_paths 10 \
    > $REPORT_DIR/10_postCTS_setup.rpt

report_timing \
    -early \
    -max_paths 10 \
    > $REPORT_DIR/11_postCTS_hold.rpt


saveDesign $OUTPUT_DIR/04_postCTS.enc


# ============================================================
# 19. SIGNAL ROUTING
# ============================================================

routeDesign


# ============================================================
# 20. POST-ROUTE OPTIMIZATION
# ============================================================

optDesign -postRoute


# ============================================================
# 21. FINAL TIMING
# ============================================================

report_timing \
    -late \
    -max_paths 20 \
    > $REPORT_DIR/12_final_setup.rpt

report_timing \
    -early \
    -max_paths 20 \
    > $REPORT_DIR/13_final_hold.rpt


# ============================================================
# 22. FINAL AREA
# ============================================================

report_area \
    > $REPORT_DIR/14_final_area.rpt


# ============================================================
# 23. FINAL POWER
# ============================================================

report_power \
    > $REPORT_DIR/15_final_power.rpt


# ============================================================
# 24. DRC
# ============================================================

verify_drc \
    > $REPORT_DIR/16_drc.rpt


# ============================================================
# 25. CONNECTIVITY
# ============================================================

verifyConnectivity \
    > $REPORT_DIR/17_connectivity.rpt


# ============================================================
# 26. FILLER CELLS
# ============================================================

# IMPORTANT:
# Replace the cell names below with the actual filler cells
# present in your GPDK45 standard-cell library.

# Example:
#
# addFiller \
# -cell FILL1 FILL2 FILL4 FILL8 \
# -prefix FILL \
# -fitGap


# ============================================================
# 27. METAL FILL
# ============================================================

# Add only after confirming the correct GPDK45 metal-fill
# requirements/cell/library setup.


# ============================================================
# 28. FINAL CHECKS
# ============================================================

verify_drc \
    > $REPORT_DIR/18_final_drc.rpt

verifyConnectivity \
    > $REPORT_DIR/19_final_connectivity.rpt


# ============================================================
# 29. SAVE FINAL DATABASE
# ============================================================

saveDesign $OUTPUT_DIR/alu32_final.enc


# ============================================================
# 30. FINAL NETLIST
# ============================================================

saveNetlist $OUTPUT_DIR/alu32_final.v


# ============================================================
# 31. DEF
# ============================================================

defOut \
    -floorplan \
    $OUTPUT_DIR/alu32_final.def


# ============================================================
# 32. GDSII
# ============================================================

# The exact GDS stream-out command depends on the GPDK45
# GDS map-file/library setup. Do NOT guess the map file.


puts "================================================"
puts " ALU32 INNOVUS FLOW COMPLETED"
puts "================================================"
puts " Reports : $REPORT_DIR"
puts " Output : $OUTPUT_DIR"
puts "================================================"

