# Non-project Vivado CLI build script for Artix-7 (xc7a100tcsg324-1)
# Usage:
#   vivado -mode batch -source scripts/vivado_build.tcl -tclargs [--ooc] [--no-bitstream] [--allow-neg-wns] <top> <xdc> <out_dir> <rtl1> [<rtl2> ...]

set ooc_mode      0
set gen_bitstream 1
set allow_neg_wns 0
set part          "xc7a100tcsg324-1"
set pos_args      {}

foreach arg $argv {
    switch -- $arg {
        "--ooc"           { set ooc_mode 1; set gen_bitstream 0 }
        "--no-bitstream"  { set gen_bitstream 0 }
        "--allow-neg-wns" { set allow_neg_wns 1 }
        default           { lappend pos_args $arg }
    }
}

if {[llength $pos_args] < 4} {
    puts "ERROR: Usage: vivado -mode batch -source scripts/vivado_build.tcl -tclargs [--ooc] [--no-bitstream] [--allow-neg-wns] <top> <xdc> <out_dir> <rtl1> ..."
    exit 1
}

set top_module [lindex $pos_args 0]
set xdc_file   [lindex $pos_args 1]
set out_dir    [lindex $pos_args 2]
set rtl_files  [lrange $pos_args 3 end]

if {![file exists $xdc_file]} {
    puts "ERROR: XDC file not found: $xdc_file"
    exit 1
}
foreach f $rtl_files {
    if {![file exists $f]} {
        puts "ERROR: RTL file not found: $f"
        exit 1
    }
    read_verilog $f
}
read_xdc $xdc_file
file mkdir $out_dir

if {$ooc_mode} {
    synth_design -top $top_module -part $part -mode out_of_context
} else {
    synth_design -top $top_module -part $part
}

opt_design
place_design
phys_opt_design
route_design

write_checkpoint -force "$out_dir/${top_module}_routed.dcp"
report_timing_summary -file "$out_dir/timing_summary_${top_module}.rpt"
report_utilization -hierarchical -file "$out_dir/utilization_post_route_${top_module}.rpt"
report_timing -sort_by group -max_paths 5 -path_type full_clock_expanded -file "$out_dir/worst_setup_path_${top_module}.rpt"
report_methodology -file "$out_dir/methodology_${top_module}.rpt"
report_cdc -file "$out_dir/cdc_${top_module}.rpt"
report_drc -file "$out_dir/drc_${top_module}.rpt"

set wns [get_property SLACK [get_timing_paths -max_paths 1 -nworst 1 -setup]]
puts "INFO: Post-route WNS = $wns ns"
if {!$allow_neg_wns && $wns < 0.0} {
    puts "ERROR: Timing failed (WNS = $wns ns < 0)"
    exit 1
}

if {$gen_bitstream} {
    write_bitstream -force "$out_dir/${top_module}.bit"
}

puts "DONE: Build complete for $top_module -> $out_dir"
