#!/usr/bin/env tclsh

load ./libtclgumbo.so

puts "Testing HTTPS support..."
puts ""

# Test HTTPS
puts "Trying https://www.google.com ..."
if {[catch {
    set doc [gumbo::parseUrl "https://www.google.com"]
    set root [$doc documentElement]
    puts "✓ HTTPS works!"
    puts "  Root: [$root nodeName]"
    
    set titles [$root getElementsByTagName title]
    if {[llength $titles] > 0} {
        puts "  Title: [[lindex $titles 0] textContent]"
    }
    
    $doc delete
} err]} {
    puts "✗ HTTPS failed: $err"
    puts ""
    puts "HTTPS requires the 'tls' package."
    puts "Install with: sudo apt-get install tcl-tls"
    puts "Or: sudo apt-get install tcltls"
}
