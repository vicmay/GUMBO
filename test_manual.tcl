#!/usr/bin/env tclsh

# Read the generated header
set fp [open "gumbo_tcl.h" r]
set lines [read $fp]
close $fp

# Extract just the string content
if {![regexp {"(.*)"} $lines -> escaped_content]} {
    puts "Could not extract string"
    exit 1
}

# Unescape it
set content [subst -nocommands -novariables $escaped_content]

puts "Content length: [string length $content]"
puts "First 200 chars: [string range $content 0 200]"
puts ""

# Try to evaluate
puts "Evaluating..."
if {[catch {eval $content} err]} {
    puts "ERROR: $err"
    puts $::errorInfo
    exit 1
}

puts "SUCCESS!"
puts "\nCommands:"
foreach cmd [lsort [info commands ::gumbo::*]] {
    puts "  $cmd"
}
