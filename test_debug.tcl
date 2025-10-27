#!/usr/bin/env tclsh

lappend auto_path [pwd]
puts "auto_path: $auto_path"
puts "pwd: [pwd]"
puts ""

package require Tclgumbo

puts ""
puts "Checking for gumbo.tcl utilities..."
puts "querySelector exists: [info commands ::gumbo::querySelector]"
puts "toDict exists: [info commands ::gumbo::toDict]"
puts ""

# Try manually sourcing
puts "Manually sourcing gumbo.tcl..."
source gumbo.tcl
puts "querySelector exists now: [info commands ::gumbo::querySelector]"
