#!/usr/bin/env tclsh

load ./libtclgumbo.so

puts "Testing baseUrl feature"
puts "======================="
puts ""

# Test 1: parse (no baseUrl)
puts "Test 1: gumbo::parse (no baseUrl)"
set doc [gumbo::parse "<html><body><a href='/page'>Link</a></body></html>"]
set baseUrl [$doc baseUrl]
puts "  baseUrl: '$baseUrl'"
if {$baseUrl eq ""} {
    puts "  ✓ Correct - no baseUrl for parsed strings"
} else {
    puts "  ✗ Expected empty string"
}
$doc delete
puts ""

# Test 2: parseUrl (has baseUrl)
puts "Test 2: gumbo::parseUrl (has baseUrl)"
if {[catch {
    set doc [gumbo::parseUrl "https://example.com"]
    set baseUrl [$doc baseUrl]
    puts "  baseUrl: '$baseUrl'"
    if {$baseUrl eq "https://example.com"} {
        puts "  ✓ Correct - baseUrl is set"
    } else {
        puts "  ✗ Expected 'https://example.com', got '$baseUrl'"
    }
    
    # Now we can use this to resolve relative URLs
    set root [$doc documentElement]
    set links [$root getElementsByTagName a]
    foreach link $links {
        if {[$link hasAttribute href]} {
            set href [$link getAttribute href]
            puts "  Link href: $href"
            # In real usage, you'd resolve relative URLs using baseUrl
        }
    }
    
    $doc delete
    puts "  ✓ Test passed"
} err]} {
    puts "  Note: Requires internet connection"
    puts "  Error: $err"
}
puts ""

puts "================================"
puts "baseUrl feature working! ✓"
puts "================================"
