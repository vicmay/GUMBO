#!/usr/bin/env tclsh
#
# Convert gumbo.tcl into a C string literal
#

set fp [open "gumbo.tcl" r]
set content [read $fp]
close $fp

# Remove comment lines
regsub -all -line {^\s*#[^\n]*\n} $content "" content

# Remove blank lines  
regsub -all -line {^\s*\n} $content "" content

set out [open "gumbo_tcl.h" w]

puts $out "/* Auto-generated from gumbo.tcl - DO NOT EDIT */"
puts $out "static const char gumbo_tcl_script\[\] = "

# Split into lines and output each as a separate string
set lines [split $content "\n"]
foreach line $lines {
    # Escape backslashes and quotes
    set line [string map {\\ \\\\ \" \\\"} $line]
    puts $out "\"$line\\n\""
}

puts $out ";"

close $out

puts "Generated gumbo_tcl.h"
