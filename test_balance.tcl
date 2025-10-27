#!/usr/bin/env tclsh

# Read the header and extract the string
set fp [open "gumbo_tcl.h" r]
set content [read $fp]
close $fp

# Extract the string content (between quotes)
if {![regexp {"([^"]*)"} $content -> script]} {
    puts "ERROR: Could not extract script"
    exit 1
}

# Count braces
set open_braces [regexp -all {\{} $script]
set close_braces [regexp -all {\}} $script]

puts "Open braces: $open_braces"
puts "Close braces: $close_braces"

if {$open_braces != $close_braces} {
    puts "ERROR: Unbalanced braces!"
    exit 1
}

puts "Braces are balanced"

# Try to evaluate it
puts "\nTrying to evaluate..."
if {[catch {eval $script} err]} {
    puts "ERROR: $err"
    puts $::errorInfo
    exit 1
}

puts "SUCCESS!"
puts "\nCommands created:"
foreach cmd [lsort [info commands ::gumbo::*]] {
    puts "  $cmd"
}
