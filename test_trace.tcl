#!/usr/bin/env tclsh

# Enable command tracing
proc tracer {args} {
    puts stderr "TRACE: $args"
}
trace add execution proc enter tracer

lappend auto_path [pwd]
package require Tclgumbo

puts "\nCommands in ::gumbo:"
foreach cmd [info commands ::gumbo::*] {
    puts "  $cmd"
}
