#!/usr/bin/env tclsh

set auto_path [linsert $auto_path 0 [pwd]]
package require Tclgumbo

puts "querySelector: [info commands ::gumbo::querySelector]"
puts "toDict: [info commands ::gumbo::toDict]"

if {[info exists ::gumbo::_load_error]} {
    puts "Load error: $::gumbo::_load_error"
}

if {[info commands ::gumbo::querySelector] ne ""} {
    puts "SUCCESS - utilities loaded!"
} else {
    puts "FAILED - utilities not loaded"
}
