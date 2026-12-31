# Original script. Measures one multiplier family on an AMD part with the paper's method: one registered instance,
# area from a relaxed 12 ns pass, delay from a second pass at the period the first one achieved.
# usage: vivado -mode batch -source run.tcl -tclargs <kind: ab|sfd|sff> <part> <out> <dir with sfd/ and sff/ netlists> [widths]
lassign $argv kind part out nets widths
if {$widths eq ""} { set widths {4 8 12 16} } ;# optional: subset, so widths can run in parallel
set f [open $out w]
puts $f "# Vivado [version -short] $part kind=$kind slices=[get_property SLICES [get_parts $part]] luts=[get_property LUT_ELEMENTS [get_parts $part]] dsps=[get_property DSP [get_parts $part]]"
foreach W $widths {
  set per 12.0
  foreach pass {area delay} {
    create_project -in_memory -part $part
    set v [open top_$kind.v w]
    set P [expr {2*$W-1}]; set M [expr {$W-1}]
    if {$kind eq "ab"} { set inst "(* use_dsp=\"no\" *) wire \[$P:0\] t=a*b; assign w=t;" } else { set inst "${kind}_mult_${W}x${W} u(.a(a),.b(b),.r(w));"; read_verilog $nets/$kind/${kind}_mult_${W}x${W}.v }
    puts $v "module top(input clk, input \[$M:0\] ai,bi, output reg \[$P:0\] p); reg \[$M:0\] a,b; wire \[$P:0\] w; $inst always @(posedge clk) begin a<=ai; b<=bi; p<=w; end endmodule"
    close $v; read_verilog top_$kind.v
    set x [open top_$kind.xdc w]; puts $x "create_clock -period $per -name clk \[get_ports clk\]\nset_false_path -from \[get_ports {ai* bi*}\]\nset_false_path -to \[all_outputs\]"; close $x
    read_xdc top_$kind.xdc
    synth_design -top top -part $part -flatten_hierarchy rebuilt; opt_design; place_design; phys_opt_design; route_design
    set wns [get_property SLACK [get_timing_paths -max_paths 1 -from [all_registers] -to [all_registers]]]
    set d [expr {$per-$wns}]
    if {$pass eq "area"} {
      set s {}; set l {}
      foreach c [get_cells -hier -filter {REF_NAME =~ LUT* || REF_NAME =~ CARRY* || REF_NAME =~ MUXF*}] {
        set loc [get_property LOC $c]; if {![string match SLICE_* $loc]} continue
        lappend s $loc
        if {[string match LUT* [get_property REF_NAME $c]]} { lappend l $loc/[string index [lindex [split [get_property BEL $c] .] 1] 0] }
      }
      set sl [llength [lsort -unique $s]]; set lu [llength [lsort -unique $l]]; set d1 $d; set per [format %.2f $d]
    }
    set dsp [llength [get_cells -hier -quiet -filter {REF_NAME =~ DSP*}]]
    close_project
  }
  puts $f "$kind W=$W slices=$sl luts=$lu dsps=$dsp delay=[format %.2f [expr {min($d,$d1)}]]"; flush $f
}
close $f
