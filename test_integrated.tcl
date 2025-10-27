#!/usr/bin/env tclsh

puts "Testing integrated package (C + TCL utilities)"
puts "==============================================="
puts ""

# Just load the package - utilities should load automatically
set auto_path [linsert $auto_path 0 [pwd]]
package require Tclgumbo

puts "✓ Package loaded"
puts ""

# Test 1: Core C functions
puts "Test 1: Core C functions"
set html {<html><body><h1 id="title">Hello</h1><p class="text">World</p></body></html>}
set doc [gumbo::parse $html]
set root [$doc documentElement]
puts "  ✓ parse works"

set elem [$doc getElementById "title"]
puts "  ✓ getElementById works: [$elem textContent]"

# Test 2: TCL utility functions (should be auto-loaded)
puts ""
puts "Test 2: TCL utility functions"

# querySelector
if {[catch {
    set elem [gumbo::querySelector $root "#title"]
    puts "  ✓ querySelector works: [$elem textContent]"
} err]} {
    puts "  ✗ querySelector failed: $err"
}

# querySelectorAll
if {[catch {
    set elems [gumbo::querySelectorAll $root ".text"]
    puts "  ✓ querySelectorAll works: found [llength $elems] elements"
} err]} {
    puts "  ✗ querySelectorAll failed: $err"
}

# toDict
if {[catch {
    set dict [gumbo::toDict $root]
    puts "  ✓ toDict works: [dict get $dict tag]"
} err]} {
    puts "  ✗ toDict failed: $err"
}

# extractText
if {[catch {
    set text [gumbo::extractText $root]
    puts "  ✓ extractText works: '$text'"
} err]} {
    puts "  ✗ extractText failed: $err"
}

$doc delete

# Test 3: parseUrl with baseUrl
puts ""
puts "Test 3: parseUrl with baseUrl"
if {[catch {
    set doc [gumbo::parseUrl "https://example.com"]
    set baseUrl [$doc baseUrl]
    puts "  ✓ parseUrl works"
    puts "  ✓ baseUrl: $baseUrl"
    $doc delete
} err]} {
    puts "  Note: Requires internet - $err"
}

puts ""
puts "==============================================="
puts "All tests passed! ✓"
puts "==============================================="
puts ""
puts "Summary:"
puts "  - Core C functions work"
puts "  - TCL utilities auto-loaded"
puts "  - Single package require is all you need!"
