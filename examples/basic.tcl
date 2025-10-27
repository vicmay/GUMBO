#!/usr/bin/env tclsh
#
# Basic example of using TclGumbo
#
lappend auto_path [pwd]
package require Tclgumbo

# Simple HTML string
set html {
    <html>
    <head>
        <title>My Web Page</title>
    </head>
    <body>
        <h1>Welcome to TclGumbo</h1>
        <p>This is a simple example of parsing HTML with TCL.</p>
        <p>TclGumbo makes it easy to work with HTML documents.</p>
    </body>
    </html>
}

# Parse the HTML
puts "Parsing HTML..."
set doc [gumbo::parse $html]

# Get the root element
set root [$doc documentElement]
puts "Root element: [$root nodeName]"

# Get the title
set titles [$root getElementsByTagName title]
if {[llength $titles] > 0} {
    set title [lindex $titles 0]
    puts "Page title: [$title textContent]"
}

# Get all paragraphs
set paragraphs [$root getElementsByTagName p]
puts "\nFound [llength $paragraphs] paragraph(s):"
foreach p $paragraphs {
    puts "  - [$p textContent]"
}

# Get the h1 element
set h1s [$root getElementsByTagName h1]
if {[llength $h1s] > 0} {
    set h1 [lindex $h1s 0]
    puts "\nHeading: [$h1 textContent]"
}

# Clean up
$doc delete
puts "\nDone!"
