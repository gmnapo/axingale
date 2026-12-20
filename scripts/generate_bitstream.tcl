# Default project name (matches Makefile PRJ_NAME)
set _xil_proj_name_ "prj"

if { $::argc > 0 } {
  for {set i 0} {$i < $::argc} {incr i} {
    set option [string trim [lindex $::argv $i]]
    switch -regexp -- $option {
      "--project_name" { incr i; set _xil_proj_name_ [lindex $::argv $i] }
    }
  }
}

# Open the existing project
open_project "${_xil_proj_name_}.xpr"
set_property top design_1_wrapper [current_fileset]
update_compile_order -fileset sources_1

# Run Synthesis
puts "-----------------------------------------"
puts "          STARTING SYNTHESIS             "
puts "-----------------------------------------"
reset_run synth_1
# Change -jobs to the number of CPU cores you want to use
launch_runs synth_1 -jobs 4
wait_on_run synth_1

# Check if synthesis succeeded before continuing
if {[get_property PROGRESS [get_runs synth_1]] != "100%"} {
    puts "ERROR: Synthesis failed. Check the logs."
    exit 1
}

# Run Implementation and Bitstream Generation
puts "-----------------------------------------"
puts "   STARTING IMPLEMENTATION & BITSTREAM   "
puts "-----------------------------------------"
# The -to_step flag tells it to run all implementation steps AND generate the .bit file

# Apply the Performance_Explore strategy to 'impl_1'
# (automatically sets Explore directives for opt/place/phys_opt/route)
set_property strategy Performance_Explore [get_runs impl_1]

launch_runs impl_1 -to_step write_bitstream -jobs 4
wait_on_run impl_1

# Check if implementation succeeded
if {[get_property PROGRESS [get_runs impl_1]] != "100%"} {
    puts "ERROR: Implementation or Bitstream generation failed. Check the logs."
    exit 1
}

puts "-----------------------------------------"
puts "     BITSTREAM GENERATED SUCCESSFULLY!   "
puts "-----------------------------------------"
exit 0
