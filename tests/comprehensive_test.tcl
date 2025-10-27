#!/usr/bin/env tclsh
#
# Comprehensive test of TclGumbo functionality
#

puts "=========================================="
puts "TclGumbo Comprehensive Test Suite"
puts "=========================================="
puts ""

# Load the library
puts "1. Loading library..."
if {[catch {load ./libtclgumbo.so} err]} {
    puts "ERROR: Failed to load library: $err"
    exit 1
}
puts "   ✓ Library loaded successfully"
puts ""

# Test 1: Basic parsing
puts "2. Testing basic HTML parsing..."
set html {<html><body><h1>Hello World</h1></body></html>}
if {[catch {set doc [gumbo::parse $html]} err]} {
    puts "   ERROR: Parse failed: $err"
    exit 1
}
puts "   ✓ HTML parsed successfully"
puts "   Document object: $doc"
puts ""

# Test 2: Get document element
puts "3. Testing documentElement..."
if {[catch {set root [$doc documentElement]} err]} {
    puts "   ERROR: documentElement failed: $err"
    exit 1
}
set tagname [$root nodeName]
puts "   ✓ Root element retrieved"
puts "   Root tag: $tagname"
if {$tagname ne "html"} {
    puts "   ERROR: Expected 'html', got '$tagname'"
    exit 1
}
puts ""

# Test 3: getElementsByTagName
puts "4. Testing getElementsByTagName..."
set h1_list [$root getElementsByTagName h1]
puts "   Found [llength $h1_list] h1 element(s)"
if {[llength $h1_list] == 0} {
    puts "   ERROR: No h1 elements found"
    exit 1
}
set h1 [lindex $h1_list 0]
puts "   ✓ getElementsByTagName works"
puts ""

# Test 4: textContent
puts "5. Testing textContent..."
set text [$h1 textContent]
puts "   H1 text: '$text'"
if {$text ne "Hello World"} {
    puts "   ERROR: Expected 'Hello World', got '$text'"
    exit 1
}
puts "   ✓ textContent works"
puts ""

# Test 5: nodeType
puts "6. Testing nodeType..."
set type [$h1 nodeType]
puts "   H1 node type: $type"
if {$type ne "element"} {
    puts "   ERROR: Expected 'element', got '$type'"
    exit 1
}
puts "   ✓ nodeType works"
puts ""

# Test 6: Attributes
puts "7. Testing attributes..."
set html2 {<html><body><a href="http://example.com" class="link" id="mylink">Link</a></body></html>}
set doc2 [gumbo::parse $html2]
set root2 [$doc2 documentElement]
set links [$root2 getElementsByTagName a]
set link [lindex $links 0]

set href [$link getAttribute href]
puts "   href attribute: $href"
if {$href ne "http://example.com"} {
    puts "   ERROR: Wrong href value"
    exit 1
}

set has_href [$link hasAttribute href]
set has_foo [$link hasAttribute foo]
puts "   hasAttribute href: $has_href"
puts "   hasAttribute foo: $has_foo"
if {!$has_href || $has_foo} {
    puts "   ERROR: hasAttribute not working correctly"
    exit 1
}

set attrs [$link attributes]
puts "   All attributes: $attrs"
puts "   ✓ Attribute methods work"
puts ""

# Test 7: getElementById
puts "8. Testing getElementById..."
set elem [$doc2 getElementById "mylink"]
if {$elem eq ""} {
    puts "   ERROR: getElementById failed to find element"
    exit 1
}
set elem_text [$elem textContent]
puts "   Found element with id='mylink': '$elem_text'"
puts "   ✓ getElementById works"
puts ""

# Test 8: childNodes
puts "9. Testing childNodes..."
set body_list [$root2 getElementsByTagName body]
set body [lindex $body_list 0]
set children [$body childNodes]
puts "   Body has [llength $children] child node(s)"
if {[llength $children] == 0} {
    puts "   ERROR: Body should have children"
    exit 1
}
puts "   ✓ childNodes works"
puts ""

# Test 9: firstChild and lastChild
puts "10. Testing firstChild and lastChild..."
set first [$body firstChild]
set last [$body lastChild]
if {$first eq ""} {
    puts "   ERROR: firstChild returned empty"
    exit 1
}
puts "   First child type: [$first nodeType]"
puts "   ✓ firstChild and lastChild work"
puts ""

# Test 10: innerHTML and outerHTML
puts "11. Testing innerHTML and outerHTML..."
set inner [$body innerHTML]
set outer [$link outerHTML]
puts "   Body innerHTML length: [string length $inner]"
puts "   Link outerHTML: $outer"
if {[string length $inner] == 0} {
    puts "   ERROR: innerHTML is empty"
    exit 1
}
if {![string match "*<a*>*</a>*" $outer]} {
    puts "   ERROR: outerHTML doesn't contain expected tags"
    exit 1
}
puts "   ✓ innerHTML and outerHTML work"
puts ""

# Test 11: getElementsByClassName
puts "12. Testing getElementsByClassName..."
set html3 {<html><body><div class="box">Box1</div><div class="box">Box2</div></body></html>}
set doc3 [gumbo::parse $html3]
set root3 [$doc3 documentElement]
set boxes [$root3 getElementsByClassName "box"]
puts "   Found [llength $boxes] elements with class='box'"
if {[llength $boxes] != 2} {
    puts "   ERROR: Expected 2 boxes, found [llength $boxes]"
    exit 1
}
puts "   ✓ getElementsByClassName works"
puts ""

# Test 12: Parent and sibling navigation
puts "13. Testing parent and sibling navigation..."
set html4 {<html><body><p>First</p><p>Second</p><p>Third</p></body></html>}
set doc4 [gumbo::parse $html4]
set root4 [$doc4 documentElement]
set paras [$root4 getElementsByTagName p]
set second [lindex $paras 1]

set parent [$second parentNode]
if {$parent eq ""} {
    puts "   ERROR: parentNode returned empty"
    exit 1
}
puts "   Parent of second <p>: [$parent nodeName]"

set prev [$second previousSibling]
set next [$second nextSibling]
if {$prev ne ""} {
    set prev_text [string trim [$prev textContent]]
    if {$prev_text ne ""} {
        puts "   Previous sibling text: '$prev_text'"
    }
}
if {$next ne ""} {
    set next_text [string trim [$next textContent]]
    if {$next_text ne ""} {
        puts "   Next sibling text: '$next_text'"
    }
}
puts "   ✓ Parent and sibling navigation works"
puts ""

# Test 13: Complex HTML
puts "14. Testing complex HTML structure..."
set html5 {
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
                <p>Article content.</p>
            </article>
        </main>
    </body>
    </html>
}
set doc5 [gumbo::parse $html5]
set root5 [$doc5 documentElement]

set titles [$root5 getElementsByTagName title]
if {[llength $titles] > 0} {
    puts "   Title: [[lindex $titles 0] textContent]"
}

set articles [$root5 getElementsByTagName article]
puts "   Found [llength $articles] article(s)"

set nav_links [$root5 getElementsByTagName a]
puts "   Found [llength $nav_links] link(s)"

if {[llength $articles] != 1} {
    puts "   ERROR: Expected 1 article"
    exit 1
}
if {[llength $nav_links] != 2} {
    puts "   ERROR: Expected 2 links"
    exit 1
}
puts "   ✓ Complex HTML parsing works"
puts ""

# Test 14: Malformed HTML
puts "15. Testing malformed HTML handling..."
set html6 {<html><body><p>Unclosed<div>Nested</p></div></body></html>}
if {[catch {set doc6 [gumbo::parse $html6]} err]} {
    puts "   ERROR: Parser crashed on malformed HTML: $err"
    exit 1
}
set root6 [$doc6 documentElement]
set paras6 [$root6 getElementsByTagName p]
puts "   Found [llength $paras6] paragraph(s) in malformed HTML"
puts "   ✓ Malformed HTML handled gracefully"
$doc6 delete
puts ""

# Test 15: Empty HTML
puts "16. Testing empty HTML..."
set html7 {}
set doc7 [gumbo::parse $html7]
set root7 [$doc7 documentElement]
set tagname7 [$root7 nodeName]
puts "   Root of empty HTML: $tagname7"
if {$tagname7 ne "html"} {
    puts "   ERROR: Expected 'html' element"
    exit 1
}
puts "   ✓ Empty HTML creates valid document"
$doc7 delete
puts ""

# Test 16: Multiple queries
puts "17. Testing multiple queries on same document..."
set all_divs [$root5 getElementsByTagName div]
set all_ps [$root5 getElementsByTagName p]
set all_h2s [$root5 getElementsByTagName h2]
puts "   Found [llength $all_divs] div(s)"
puts "   Found [llength $all_ps] p(s)"
puts "   Found [llength $all_h2s] h2(s)"
puts "   ✓ Multiple queries work"
puts ""

# Test 17: Node command persistence
puts "18. Testing node command persistence..."
set test_node [lindex $paras 0]
set text1 [$test_node textContent]
set text2 [$test_node textContent]
if {$text1 ne $text2} {
    puts "   ERROR: Node command not persistent"
    exit 1
}
puts "   ✓ Node commands are persistent"
puts ""

# Clean up all documents
puts "19. Cleaning up documents..."
$doc delete
$doc2 delete
$doc3 delete
$doc4 delete
$doc5 delete
puts "   ✓ All documents deleted successfully"
puts ""

# Test 18: Parse file
puts "20. Testing parseFile..."
set test_html_file "/tmp/test_gumbo.html"
set fp [open $test_html_file w]
puts $fp {<html><head><title>File Test</title></head><body><p>From file</p></body></html>}
close $fp

if {[catch {set doc_file [gumbo::parseFile $test_html_file]} err]} {
    puts "   ERROR: parseFile failed: $err"
    exit 1
}
set root_file [$doc_file documentElement]
set title_list [$root_file getElementsByTagName title]
if {[llength $title_list] > 0} {
    set title_text [[lindex $title_list 0] textContent]
    puts "   File title: '$title_text'"
    if {$title_text ne "File Test"} {
        puts "   ERROR: Wrong title from file"
        exit 1
    }
}
$doc_file delete
file delete $test_html_file
puts "   ✓ parseFile works"
puts ""

# Final summary
puts "=========================================="
puts "ALL TESTS PASSED! ✓"
puts "=========================================="
puts ""
puts "Summary:"
puts "  - Library loading: ✓"
puts "  - HTML parsing: ✓"
puts "  - Document methods: ✓"
puts "  - Node methods: ✓"
puts "  - Element queries: ✓"
puts "  - Attribute access: ✓"
puts "  - Content extraction: ✓"
puts "  - DOM navigation: ✓"
puts "  - Complex HTML: ✓"
puts "  - Malformed HTML: ✓"
puts "  - File parsing: ✓"
puts "  - Memory management: ✓"
puts ""
puts "TclGumbo is working correctly!"
