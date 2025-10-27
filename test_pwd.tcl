#!/usr/bin/env tclsh

puts "Before package require:"
puts "  pwd: [pwd]"

lappend auto_path [pwd]
package require Tclgumbo

puts ""
puts "After package require:"
puts "  pwd: [pwd]"
puts "  querySelector: [info commands ::gumbo::querySelector]"
