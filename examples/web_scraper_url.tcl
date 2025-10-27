#!/usr/bin/env tclsh
#
# Example: Scrape a website directly from URL
#

# Add parent directory to path
set script_dir [file dirname [info script]]
lappend auto_path [file dirname $script_dir]

# Load the library
load [file join [file dirname $script_dir] libtclgumbo.so]

proc scrape_website {url} {
    puts "Scraping: $url"
    puts [string repeat "=" 60]
    puts ""
    
    # Fetch and parse
    if {[catch {set doc [gumbo::parseUrl $url]} err]} {
        puts "Error fetching URL: $err"
        return
    }
    
    set root [$doc documentElement]
    
    # Extract title
    set titles [$root getElementsByTagName title]
    if {[llength $titles] > 0} {
        puts "Title: [[lindex $titles 0] textContent]"
        puts ""
    }
    
    # Extract meta description
    set metas [$root getElementsByTagName meta]
    foreach meta $metas {
        if {[$meta getAttribute name] eq "description"} {
            puts "Description: [$meta getAttribute content]"
            puts ""
            break
        }
    }
    
    # Extract all headings
    puts "Headings:"
    foreach level {h1 h2 h3} {
        set headings [$root getElementsByTagName $level]
        foreach heading $headings {
            set text [string trim [$heading textContent]]
            if {$text ne ""} {
                puts "  [$heading nodeName]: $text"
            }
        }
    }
    puts ""
    
    # Extract all links
    puts "Links:"
    set links [$root getElementsByTagName a]
    set count 0
    foreach link $links {
        if {[$link hasAttribute href]} {
            set href [$link getAttribute href]
            set text [string trim [$link textContent]]
            if {$text ne "" && $href ne ""} {
                puts "  $text"
                puts "    -> $href"
                incr count
                if {$count >= 10} {
                    puts "  ... and [expr {[llength $links] - 10}] more links"
                    break
                }
            }
        }
    }
    puts ""
    
    # Extract images
    puts "Images:"
    set images [$root getElementsByTagName img]
    set count 0
    foreach img $images {
        if {[$img hasAttribute src]} {
            set src [$img getAttribute src]
            set alt [$img getAttribute alt]
            puts "  $alt"
            puts "    -> $src"
            incr count
            if {$count >= 5} {
                puts "  ... and [expr {[llength $images] - 5}] more images"
                break
            }
        }
    }
    puts ""
    
    $doc delete
}

# Example usage
if {$argc > 0} {
    set url [lindex $argv 0]
} else {
    # Default to example.com
    set url "http://example.com"
}

puts "Web Scraper Example"
puts "==================="
puts ""

if {[catch {
    scrape_website $url
    puts "Scraping completed successfully!"
} err]} {
    puts "Error: $err"
    puts ""
    puts "Usage: $argv0 \[url\]"
    puts "Example: $argv0 http://example.com"
    exit 1
}
