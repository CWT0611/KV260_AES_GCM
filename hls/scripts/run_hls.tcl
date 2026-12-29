# AES-128-GCM HLS project for KV260 / Kria K26
# Run from the project root with Vitis HLS Tcl:
#   vitis_hls -f scripts/run_hls.tcl
#
# Initial target clock is 10 ns (100 MHz) for a conservative first pass.
# It is a synthesis constraint, NOT a measured operating frequency.

set PROJECT_NAME "aes128_gcm_kv260"
set SOLUTION_NAME "solution1"
set PART_NAME "xck26-sfvc784-2LV-c"
set CLOCK_NS 10.0

open_project -reset $PROJECT_NAME
set_top test
add_files "src/test.cpp" -cflags "-Iinclude"
add_files -tb "tb/main.cpp" -cflags "-Isrc -Iinclude"
add_files -tb "tb/gld.dat"

open_solution -reset $SOLUTION_NAME -flow_target vivado
set_part $PART_NAME
create_clock -period $CLOCK_NS -name default

# Stage 1: software reference test
csim_design

# Stage 2: synthesize C++ into RTL
csynth_design

# Stage 3: compare RTL simulation against the C testbench
cosim_design

# Package as a Vivado IP Catalog component.
export_design -format ip_catalog -rtl verilog

exit
