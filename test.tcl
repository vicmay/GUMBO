#!/usr/bin/env tclsh
#
# Test suite for TclGumbo package
#

# Load the package
lappend auto_path [file dirname [info script]]
package require Tclgumbo

puts "TclGumbo Test Suite"
puts "==================\n"

set test_count 0
set pass_count 0
set fail_count 0

proc test {name script expected} {
    global test_count pass_count fail_count
    incr test_count
    
    puts -nonewline "Test $test_count: $name ... "
    
    if {[catch {set result [uplevel 1 $script]} err]} {
        puts "ERROR: $err"
        incr fail_count
        return
    }
    
    if {$result eq $expected} {
        puts "PASS"
        incr pass_count
    } else {
        puts "FAIL"
        puts "  Expected: $expected"
        puts "  Got: $result"
        incr fail_count
    }
}

# Test 1: Basic parsing
puts "Test 1: Basic HTML parsing"
set html {<html><body><h1>Hello World</h1></body></html>}
set doc [gumbo::parse $html]
set root [$doc documentElement]
set tagname [$root nodeName]
puts "  Root tag: $tagname"
test "Root element is html" {set tagname} "html"

# Test 2: Get text content
puts "\nTest 2: Text content extraction"
set h1_list [$root getElementsByTagName h1]
set h1 [lindex $h1_list 0]
set text [$h1 textContent]
puts "  H1 text: $text"
test "H1 contains 'Hello World'" {set text} "Hello World"

# Test 3: Node type
puts "\nTest 3: Node type detection"
set nodetype [$h1 nodeType]
puts "  H1 node type: $nodetype"
test "H1 is element type" {set nodetype} "element"

# Test 4: Child nodes
puts "\nTest 4: Child node navigation"
set body_list [$root getElementsByTagName body]
set body [lindex $body_list 0]
set children [$body childNodes]
puts "  Body has [llength $children] child(ren)"
test "Body has at least 1 child" {expr {[llength $children] >= 1}} 1

# Test 5: Attributes
puts "\nTest 5: Attribute handling"
set html2 {<html><body><a href="http://example.com" class="link">Link</a></body></html>}
set doc2 [gumbo::parse $html2]
set root2 [$doc2 documentElement]
set links [$root2 getElementsByTagName a]
set link [lindex $links 0]
set href [$link getAttribute href]
puts "  Link href: $href"
test "Link has correct href" {set href} "http://example.com"

# Test 6: Has attribute
puts "\nTest 6: Attribute existence check"
set has_href [$link hasAttribute href]
set has_id [$link hasAttribute id]
puts "  Has href: $has_href"
puts "  Has id: $has_id"
test "Link has href attribute" {set has_href} 1
test "Link doesn't have id attribute" {set has_id} 0

# Test 7: Get all attributes
puts "\nTest 7: Get all attributes"
set attrs [$link attributes]
puts "  Attributes: $attrs"
test "Attributes dict has href" {dict exists $attrs href} 1

# Test 8: innerHTML
puts "\nTest 8: innerHTML extraction"
set inner [$body innerHTML]
puts "  Body innerHTML length: [string length $inner]"
test "innerHTML is not empty" {expr {[string length $inner] > 0}} 1

# Test 9: outerHTML
puts "\nTest 9: outerHTML extraction"
set outer [$link outerHTML]
puts "  Link outerHTML: $outer"
test "outerHTML contains tag" {string match "*<a*>*</a>*" $outer} 1

# Test 10: getElementById
puts "\nTest 10: Find element by ID"
set html3 {<html><body><div id="main">Content</div></body></html>}
set doc3 [gumbo::parse $html3]
set main [$doc3 getElementById main]
if {$main ne ""} {
    set main_text [$main textContent]
    puts "  Main div text: $main_text"
    test "Found element by ID" {set main_text} "Content"
} else {
    puts "  FAIL: Could not find element by ID"
    incr fail_count
    incr test_count
}

# Test 11: getElementsByClassName
puts "\nTest 11: Find elements by class name"
set html4 {<html><body><div class="box">Box 1</div><div class="box">Box 2</div></body></html>}
set doc4 [gumbo::parse $html4]
set root4 [$doc4 documentElement]
set boxes [$root4 getElementsByClassName box]
puts "  Found [llength $boxes] elements with class 'box'"
test "Found 2 elements by class" {llength $boxes} 2

# Test 12: Parent/sibling navigation
puts "\nTest 12: Parent and sibling navigation"
set html5 {<html><body><p>First</p><p>Second</p><p>Third</p></body></html>}
set doc5 [gumbo::parse $html5]
set root5 [$doc5 documentElement]
set paras [$root5 getElementsByTagName p]
set second [lindex $paras 1]
set prev [$second previousSibling]
set next [$second nextSibling]
if {$prev ne ""} {
    set prev_text [$prev textContent]
    puts "  Previous sibling: $prev_text"
}
if {$next ne ""} {
    set next_text [$next textContent]
    puts "  Next sibling: $next_text"
}

# Test 13: Complex HTML
puts "\nTest 13: Complex HTML structure"
set html6 {
    <!DOCTYPE html>
    <html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>Test Page</title>
    </head>
    <body>
        <header>
            <h1>Main Title</h1>
            <nav>
                <ul>
                    <li><a href="/">Home</a></li>
                    <li><a href="/about">About</a></li>
                </ul>
            </nav>
        </header>
        <main>
            <article>
                <h2>Article Title</h2>
                <p>Article content goes here.</p>
            </article>
        </main>
        <footer>
            <p>&copy; 2024 Test</p>
        </footer>
    </body>
    </html>
}
set doc6 [gumbo::parse $html6]
set root6 [$doc6 documentElement]
set articles [$root6 getElementsByTagName article]
puts "  Found [llength $articles] article(s)"
test "Found 1 article" {llength $articles} 1

set nav_links [$root6 getElementsByTagName a]
puts "  Found [llength $nav_links] link(s)"
test "Found 2 navigation links" {llength $nav_links} 2

# Test 14: Malformed HTML (Gumbo should handle gracefully)
puts "\nTest 14: Malformed HTML handling"
set html7 {<html><body><p>Unclosed paragraph<div>Nested incorrectly</p></div></body></html>}
if {[catch {set doc7 [gumbo::parse $html7]} err]} {
    puts "  FAIL: Parser crashed on malformed HTML: $err"
    incr fail_count
    incr test_count
} else {
    puts "  Parser handled malformed HTML gracefully"
    set root7 [$doc7 documentElement]
    set paras7 [$root7 getElementsByTagName p]
    puts "  Found [llength $paras7] paragraph(s)"
    test "Parser recovered from malformed HTML" {expr {[llength $paras7] > 0}} 1
    $doc7 delete
}

# Test 15: Empty HTML
puts "\nTest 15: Empty HTML"
set html8 {}
set doc8 [gumbo::parse $html8]
set root8 [$doc8 documentElement]
set tagname8 [$root8 nodeName]
puts "  Root tag of empty HTML: $tagname8"
test "Empty HTML creates html element" {set tagname8} "html"
$doc8 delete

# Cleanup
$doc delete
$doc2 delete
$doc3 delete
$doc4 delete
$doc5 delete
$doc6 delete

# Summary
puts "\n" 
puts "Test Summary"
puts "============"
puts "Total tests: $test_count"
puts "Passed: $pass_count"
puts "Failed: $fail_count"

if {$fail_count == 0} {
    puts "\nAll tests passed! ✓"
    exit 0
} else {
    puts "\nSome tests failed."
    exit 1
}
