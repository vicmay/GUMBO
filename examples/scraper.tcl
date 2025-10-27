#!/usr/bin/env tclsh
#
# Example: Web scraper that extracts structured data
#

package require TclGumbo
package require http

proc fetch_url {url} {
    set token [http::geturl $url]
    set html [http::data $token]
    http::cleanup $token
    return $html
}

proc scrape_page {html} {
    set doc [gumbo::parse $html]
    set root [$doc documentElement]
    
    set data [dict create]
    
    # Get page title
    set titles [$root getElementsByTagName title]
    if {[llength $titles] > 0} {
        set title [lindex $titles 0]
        dict set data title [$title textContent]
    }
    
    # Get all headings
    set headings [list]
    foreach tag {h1 h2 h3 h4 h5 h6} {
        set elements [$root getElementsByTagName $tag]
        foreach elem $elements {
            lappend headings [list $tag [$elem textContent]]
        }
    }
    dict set data headings $headings
    
    # Get all links
    set links [list]
    set link_elements [$root getElementsByTagName a]
    foreach link $link_elements {
        set href [$link getAttribute href]
        set text [$link textContent]
        if {$href ne ""} {
            lappend links [list $text $href]
        }
    }
    dict set data links $links
    
    # Get all images
    set images [list]
    set img_elements [$root getElementsByTagName img]
    foreach img $img_elements {
        set src [$img getAttribute src]
        set alt [$img getAttribute alt]
        if {$src ne ""} {
            lappend images [list $alt $src]
        }
    }
    dict set data images $images
    
    # Get meta tags
    set meta_tags [dict create]
    set meta_elements [$root getElementsByTagName meta]
    foreach meta $meta_elements {
        set name [$meta getAttribute name]
        set property [$meta getAttribute property]
        set content [$meta getAttribute content]
        
        if {$name ne "" && $content ne ""} {
            dict set meta_tags $name $content
        } elseif {$property ne "" && $content ne ""} {
            dict set meta_tags $property $content
        }
    }
    dict set data meta $meta_tags
    
    $doc delete
    return $data
}

# Example usage with local HTML
set sample_html {
    <!DOCTYPE html>
    <html>
    <head>
        <title>Sample News Site</title>
        <meta name="description" content="Latest news and updates">
        <meta name="keywords" content="news, updates, articles">
    </head>
    <body>
        <header>
            <h1>News Today</h1>
        </header>
        <main>
            <article>
                <h2>Breaking: New TCL Package Released</h2>
                <p>A new HTML parser for TCL has been released...</p>
                <a href="/article/1">Read more</a>
            </article>
            <article>
                <h2>Technology Update</h2>
                <p>Latest developments in web parsing...</p>
                <a href="/article/2">Read more</a>
            </article>
        </main>
        <footer>
            <img src="/logo.png" alt="Site Logo">
            <a href="/about">About Us</a>
            <a href="/contact">Contact</a>
        </footer>
    </body>
    </html>
}

puts "Scraping sample HTML...\n"
set data [scrape_page $sample_html]

puts "Title: [dict get $data title]\n"

puts "Headings:"
foreach heading [dict get $data headings] {
    lassign $heading tag text
    puts "  \[$tag\] $text"
}

puts "\nLinks:"
foreach link [dict get $data links] {
    lassign $link text href
    puts "  $text -> $href"
}

puts "\nImages:"
foreach img [dict get $data images] {
    lassign $img alt src
    puts "  $alt -> $src"
}

puts "\nMeta Tags:"
dict for {key value} [dict get $data meta] {
    puts "  $key: $value"
}

puts "\n--- Example with real URL (commented out) ---"
puts "# Uncomment to fetch from a real URL:"
puts "# set html \[fetch_url \"http://example.com\"\]"
puts "# set data \[scrape_page \$html\]"
