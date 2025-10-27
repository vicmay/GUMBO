#!/usr/bin/env tclsh

lappend auto_path [pwd]

puts "Loading package..."
if {[catch {package require Tclgumbo} err]} {
    puts "Error loading package: $err"
    puts $::errorInfo
    exit 1
}

puts "Package loaded"
puts "querySelector command: [info commands ::gumbo::querySelector]"
