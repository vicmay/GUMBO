#!/usr/bin/env tclsh

puts "Loading library directly..."
load ./libtclgumbo.so Tclgumbo

puts "\nCommands:"
foreach cmd [lsort [info commands ::gumbo::*]] {
    puts "  $cmd"
}
