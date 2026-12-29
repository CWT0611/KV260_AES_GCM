# =============================================================================
# Run Vivado XSIM Behavioral Simulation for KV260 AES-128-GCM IP
# =============================================================================
set script_dir [file dirname [file normalize [info script]]]
set root_dir   [file dirname $script_dir]
set proj_xpr   [file join $root_dir "vivado_proj" "kv260_aes128_gcm.xpr"]
set ip_rtl_dir "/home/sntlab/KV260_AES_GCM/aes128_gcm_encrypt/test/hls/impl/verilog"
set sim_run_dir [file join $root_dir "vivado_proj" "kv260_aes128_gcm.sim" "sim_1" "behav" "xsim"]

open_project $proj_xpr

# Ensure .dat ROM initialization files exist in XSIM working directory for $readmemh("./...")
file mkdir $sim_run_dir
foreach f [glob -nocomplain [file join $ip_rtl_dir "*.dat"]] {
    file copy -force $f $sim_run_dir
}

# Launch behavioral simulation (elaborate & run all until $finish)
launch_simulation -simset sim_1 -mode behavioral

# Copy waveform database reference summary
puts "INFO: XSIM behavioral simulation finished. Waveform DB saved under $sim_run_dir"
close_sim -force
close_project
