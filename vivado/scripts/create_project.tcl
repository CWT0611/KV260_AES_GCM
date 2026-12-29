# =============================================================================
# Create Vivado 2026.1 Project for KV260 AES-128-GCM Encrypt IP Testing
# =============================================================================
set proj_name  "kv260_aes128_gcm"
set script_dir [file dirname [file normalize [info script]]]
set root_dir   [file dirname $script_dir]
set proj_dir   [file join $root_dir "vivado_proj"]
set ip_root    "/home/sntlab/KV260_AES_GCM/aes128_gcm_encrypt/test/hls/impl"
set rtl_dir    [file join $ip_root "verilog"]
set ip_repo    [file join $ip_root "ip"]
set part_name  "xck26-sfvc784-2LV-c"

file mkdir $proj_dir
file mkdir [file join $root_dir "reports"]

# Create project targeting KV260 part
create_project -force $proj_name $proj_dir -part $part_name

# Set KV260 SOM board part if available in XilinxBoardStore
set kv_boards [get_board_parts -quiet *kv260_som:1.4*]
if {[llength $kv_boards] > 0} {
    set_property board_part [lindex $kv_boards 0] [current_project]
    puts "INFO: Using board_part [lindex $kv_boards 0]"
} else {
    set kv_boards [get_board_parts -quiet *kv260_som*]
    if {[llength $kv_boards] > 0} {
        set_property board_part [lindex $kv_boards end] [current_project]
        puts "INFO: Using board_part [lindex $kv_boards end]"
    } else {
        puts "INFO: Using device part $part_name directly"
    }
}

# Register packaged HLS IP (user.org:hls:test:1.0) in IP Catalog for BD integration
if {[file isdirectory $ip_repo]} {
    set_property ip_repo_paths [list $ip_repo] [current_project]
    update_ip_catalog -rebuild
    puts "INFO: Registered IP repository: $ip_repo"
}

# Add exported Verilog RTL & header files from Vitis HLS IP
set verilog_files [glob -nocomplain [file join $rtl_dir "*.v"]]
set header_files  [glob -nocomplain [file join $rtl_dir "*.vh"]]
set dat_files     [glob -nocomplain [file join $rtl_dir "*.dat"]]

add_files -norecurse [concat $verilog_files $header_files]
if {[llength $dat_files] > 0} {
    add_files -norecurse $dat_files
}

# Set top module for synthesis
set_property top test [current_fileset]

# Add out-of-context timing constraint
add_files -fileset constrs_1 -norecurse [file join $root_dir "constraints" "kv260_ooc.xdc"]

# Add SystemVerilog Testbench to simulation fileset
add_files -fileset sim_1 -norecurse [file join $root_dir "sim" "tb_aes128_gcm.sv"]
if {[llength $dat_files] > 0} {
    add_files -fileset sim_1 -norecurse $dat_files
}
set_property top tb_aes128_gcm [get_filesets sim_1]
set_property top_lib xil_defaultlib [get_filesets sim_1]

# Configure XSIM runtime to run until $finish and log all signals
set_property -name {xsim.simulate.runtime} -value {all} -objects [get_filesets sim_1]
set_property -name {xsim.simulate.log_all_signals} -value {true} -objects [get_filesets sim_1]

update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

puts "INFO: Project created successfully at [file join $proj_dir ${proj_name}.xpr]"
close_project
