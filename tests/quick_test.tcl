#!/usr/bin/env tclsh

# Quick test of the rebuilt library
load ./libtclgumbo.so 

puts "Library loaded successfully!"
puts "Testing parse..."

set html {<html><body><h1>Hello World</h1></body></html>}
set doc [gumbo::parse $html]
puts "Document created: $doc"

set root [$doc documentElement]
puts "Root element: [$root nodeName]"

set h1_list [$root getElementsByTagName h1]
set h1 [lindex $h1_list 0]
puts "H1 text: [$h1 textContent]"

$doc delete
puts "Test passed!"
