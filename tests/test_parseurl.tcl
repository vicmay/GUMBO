#!/usr/bin/env tclsh
#
# Test parseUrl functionality
#

puts "Testing gumbo::parseUrl"
puts "======================="
puts ""

# Load the library
load ./libtclgumbo.so

# Test with example.com (a simple, reliable test page)
puts "Fetching and parsing http://example.com ..."
puts ""

if {[catch {
    set doc [gumbo::parseUrl "http://example.com"]
    puts "✓ Successfully fetched and parsed URL"
    puts "  Document: $doc"
    puts ""
    
    # Get the root element
    set root [$doc documentElement]
    puts "✓ Got root element: [$root nodeName]"
    puts ""
    
    # Get the title
    set titles [$root getElementsByTagName title]
    if {[llength $titles] > 0} {
        set title [lindex $titles 0]
        set title_text [$title textContent]
        puts "✓ Page title: '$title_text'"
    } else {
        puts "  No title found"
    }
    puts ""
    
    # Get all h1 elements
    set h1s [$root getElementsByTagName h1]
    puts "✓ Found [llength $h1s] h1 element(s)"
    foreach h1 $h1s {
        puts "  H1: [$h1 textContent]"
    }
    puts ""
    
    # Get all paragraphs
    set paras [$root getElementsByTagName p]
    puts "✓ Found [llength $paras] paragraph(s)"
    if {[llength $paras] > 0} {
        set first_para [lindex $paras 0]
        set para_text [$first_para textContent]
        puts "  First paragraph: [string range $para_text 0 60]..."
    }
    puts ""
    
    # Get all links
    set links [$root getElementsByTagName a]
    puts "✓ Found [llength $links] link(s)"
    foreach link $links {
        if {[$link hasAttribute href]} {
            set href [$link getAttribute href]
            set text [$link textContent]
            puts "  Link: $text -> $href"
        }
    }
    puts ""
    
    # Clean up
    $doc delete
    puts "✓ Document cleaned up"
    puts ""
    
    puts "================================"
    puts "parseUrl test PASSED! ✓"
    puts "================================"
    
} err]} {
    puts "ERROR: $err"
    puts ""
    puts "Note: This test requires internet connectivity."
    puts "If you're offline or behind a firewall, this test will fail."
    exit 1
}
