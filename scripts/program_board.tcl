set _xil_proj_name_ "prj"
set bit_file ""

if { $::argc > 0 } {
  for {set i 0} {$i < $::argc} {incr i} {
    set option [string trim [lindex $::argv $i]]
    switch -regexp -- $option {
      "--project_name" { incr i; set _xil_proj_name_ [lindex $::argv $i] }
      "--bitstream"    { incr i; set bit_file [lindex $::argv $i] }
    }
  }
}

# Locate bitstream if not explicitly provided
if { $bit_file eq "" } {
  set candidate "${_xil_proj_name_}.runs/impl_1/design_1_wrapper.bit"
  if { [file exists $candidate] } {
    set bit_file [file normalize $candidate]
  } else {
    set matches [glob -nocomplain "${_xil_proj_name_}.runs/impl_1/*.bit"]
    if { [llength $matches] > 0 } {
      set bit_file [file normalize [lindex $matches 0]]
    }
  }
}

if { $bit_file eq "" || ![file exists $bit_file] } {
  puts "ERROR: Bitstream file not found in '${_xil_proj_name_}.runs/impl_1/'. Run 'make' or 'make bitstream' first."
  exit 1
}

puts "-----------------------------------------"
puts "   CONNECTING TO VIVADO HW MANAGER       "
puts "-----------------------------------------"
puts "Bitstream: $bit_file"

open_hw_manager
connect_hw_server -allow_non_jtag

set hw_targets [get_hw_targets]
if { [llength $hw_targets] == 0 } {
  puts "ERROR: No JTAG hardware target found. Make sure the Basys-3 is powered on and connected via USB."
  disconnect_hw_server
  close_hw_manager
  exit 1
}

open_hw_target

# Prefer the Basys-3 Artix-7 device (xc7a35t), fall back to first device on chain
set hw_devices [get_hw_devices -quiet xc7a35t*]
if { [llength $hw_devices] == 0 } {
  set hw_devices [get_hw_devices -quiet]
}

if { [llength $hw_devices] == 0 } {
  puts "ERROR: No FPGA device found on the open JTAG target."
  close_hw_target
  disconnect_hw_server
  close_hw_manager
  exit 1
}

set device [lindex $hw_devices 0]
current_hw_device $device
refresh_hw_device -update_hw_probes false $device

set_property PROBES.FILE {} $device
set_property FULL_PROBES.FILE {} $device
set_property PROGRAM.FILE $bit_file $device

puts "-----------------------------------------"
puts "   PROGRAMMING FPGA ($device)            "
puts "-----------------------------------------"
program_hw_devices $device
refresh_hw_device $device

puts "-----------------------------------------"
puts "     BOARD PROGRAMMED SUCCESSFULLY!      "
puts "-----------------------------------------"

close_hw_target
disconnect_hw_server
close_hw_manager
exit 0
