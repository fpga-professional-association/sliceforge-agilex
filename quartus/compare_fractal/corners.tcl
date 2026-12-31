project_open compare
create_timing_netlist
read_sdc
foreach_in_collection op [get_available_operating_conditions] {
  set_operating_conditions $op; update_timing_netlist
  foreach b {f4 f8 f12 f16} { foreach m {setup hold} {
    set w NA
    foreach_in_collection p [get_timing_paths -$m -npaths 1 -from [get_registers "$b|*|x\[*\]"] -to [get_registers "$b|*|q\[*\]"]] { set w [get_path_info $p -slack] }
    puts "CORNER [get_operating_conditions_info $op -display_name] | $b $m slack $w" } } }
report_ucp -summary -stdout
project_close
