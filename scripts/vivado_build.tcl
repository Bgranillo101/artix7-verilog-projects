# Non-project Vivado CLI build script for Artix-7 (xc7a100tcsg324-1)
# Usage:
#   vivado -mode batch -source scripts/vivado_build.tcl -tclargs <top_module> <xdc_file> <out_dir> <rtl_file1> [<rtl_file2> ...]

if {$argc < 4} {
    puts "ERROR: Usage: vivado -mode batch -source scripts/vivado_build.tcl -tclargs <top> <xdc> <out_dir> <rtl1> ..."
    exit 1
}

set top_module [lindex $argv 0]
set xdc_file   [lindex $argv 1]
set out_dir    [lindex $argv 2]
set rtl_files  [lrange $argv 3 end]
set part       "xc7a100tcsg324-1"

file mkdir $out_dir

foreach f $rtl_files {
    read_verilog $f
}
read_xdc $xdc_file

synth_design -top $top_module -part $part
opt_design
place_design
phys_opt_design
route_design

report_timing_summary -file "$out_dir/timing_summary_${top_module}.rpt"
report_utilization    -file "$out_dir/utilization_post_route_${top_module}.rpt"
report_timing -sort_by group -max_paths 5 -path_type summary -file "$out_dir/worst_setup_path_${top_module}.rpt"
write_bitstream -force "$out_dir/${top_module}.bit"

puts "DONE: Build complete for $top_module -> $out_dir"
