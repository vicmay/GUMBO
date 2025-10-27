#!/usr/bin/env tclsh
#
# Example: Extract all links from an HTML document
#
lappend auto_path [pwd]
package require Tclgumbo

set html {
    <html>
    <head><title>Links Example</title></head>
    <body>
        <h1>My Favorite Websites</h1>
        <nav>
            <ul>
                <li><a href="https://www.tcl.tk/">TCL/Tk Official Site</a></li>
                <li><a href="https://wiki.tcl-lang.org/">TCL Wiki</a></li>
                <li><a href="https://github.com/">GitHub</a></li>
            </ul>
        </nav>
        <p>Check out <a href="https://stackoverflow.com/">Stack Overflow</a> for help.</p>
    </body>
    </html>
}

# Parse HTML
set doc [gumbo::parse $html]
set root [$doc documentElement]

# Find all links
set links [$root getElementsByTagName a]

puts "Found [llength $links] link(s):\n"

foreach link $links {
    set href [$link getAttribute href]
    set text [$link textContent]
    puts "  $text"
    puts "    -> $href\n"
}

# Clean up
$doc delete
