# =============================================================================
# Out-of-Context Synthesis & Feasibility Evaluation on KV260 (xck26)
# =============================================================================
set script_dir [file dirname [file normalize [info script]]]
set root_dir   [file dirname $script_dir]
set proj_xpr   [file join $root_dir "vivado_proj" "kv260_aes128_gcm.xpr"]
set rpt_dir    [file join $root_dir "reports"]
set ip_rtl_dir "/home/sntlab/KV260_AES_GCM/aes128_gcm_encrypt/test/hls/impl/verilog"

file mkdir $rpt_dir
open_project $proj_xpr

# Ensure ROM .dat files are visible in working directory during synthesis
foreach f [glob -nocomplain [file join $ip_rtl_dir "*.dat"]] {
    file copy -force $f [pwd]
}

# Run out-of-context synthesis targeting KV260 xck26-sfvc784-2LV-c
synth_design -top test -part xck26-sfvc784-2LV-c -mode out_of_context

# Generate evaluation reports
report_utilization -file [file join $rpt_dir "utilization_synth.rpt"]
report_utilization -hierarchical -file [file join $rpt_dir "utilization_hier.rpt"]
report_timing_summary -delay_type max -report_unconstrained -check_timing_verbose -max_paths 10 -file [file join $rpt_dir "timing_synth.rpt"]
report_power -file [file join $rpt_dir "power_synth.rpt"]

puts "INFO: Synthesis feasibility reports written to $rpt_dir"
close_design
close_project
