#!/usr/bin/env tclsh

# Read the generated header
set fp [open "gumbo_tcl.h" r]
set content [read $fp]
close $fp

# Extract just the string (remove C comment and quotes)
regexp {"([^"]*)"} $content -> script

# Unescape
set script [subst -nocommands -novariables $script]

puts "Evaluating embedded script..."
if {[catch {eval $script} err]} {
    puts "Error: $err"
    puts $::errorInfo
    exit 1
}

puts "Success!"
puts "Commands:"
foreach cmd [lsort [info commands ::gumbo::*]] {
    puts "  $cmd"
}
