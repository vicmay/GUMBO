#!/usr/bin/env tclsh
#
# Advanced web scraping example with TclGumbo
# Demonstrates real-world usage patterns
#
lappend auto_path [pwd]
package require Tclgumbo

# Source utility functions
set script_dir [file dirname [info script]]
source [file join [file dirname $script_dir] gumbo.tcl]

# Example: Blog post scraper
proc scrape_blog_post {html} {
    set doc [gumbo::parse $html]
    set root [$doc documentElement]
    
    set post [dict create]
    
    # Extract title
    set h1_list [$root getElementsByTagName h1]
    if {[llength $h1_list] > 0} {
        dict set post title [[lindex $h1_list 0] textContent]
    }
    
    # Extract author (common patterns)
    set author_selectors {
        {class "author"}
        {class "byline"}
        {class "post-author"}
    }
    
    foreach {attr value} $author_selectors {
        set authors [$root getElementsByClassName $value]
        if {[llength $authors] > 0} {
            dict set post author [[lindex $authors 0] textContent]
            break
        }
    }
    
    # Extract date
    set time_elements [$root getElementsByTagName time]
    if {[llength $time_elements] > 0} {
        set time_elem [lindex $time_elements 0]
        if {[$time_elem hasAttribute datetime]} {
            dict set post date [$time_elem getAttribute datetime]
        } else {
            dict set post date [$time_elem textContent]
        }
    }
    
    # Extract main content
    set content_selectors {
        "article"
        {class "content"}
        {class "post-content"}
        {class "entry-content"}
    }
    
    set content_node ""
    foreach selector $content_selectors {
        if {[llength $selector] == 1} {
            set nodes [$root getElementsByTagName $selector]
        } else {
            lassign $selector type value
            if {$type eq "class"} {
                set nodes [$root getElementsByClassName $value]
            }
        }
        
        if {[llength $nodes] > 0} {
            set content_node [lindex $nodes 0]
            break
        }
    }
    
    if {$content_node ne ""} {
        # Extract paragraphs
        set paragraphs [$content_node getElementsByTagName p]
        set content_text ""
        foreach p $paragraphs {
            append content_text [gumbo::extractText $p] "\n\n"
        }
        dict set post content [string trim $content_text]
        
        # Extract images in content
        set images [gumbo::extractImages $content_node]
        dict set post images $images
        
        # Extract links in content
        set links [gumbo::extractLinks $content_node]
        dict set post links $links
    }
    
    # Extract tags/categories
    set tags [list]
    set tag_containers [$root getElementsByClassName "tags"]
    if {[llength $tag_containers] == 0} {
        set tag_containers [$root getElementsByClassName "categories"]
    }
    
    foreach container $tag_containers {
        set tag_links [$container getElementsByTagName a]
        foreach tag_link $tag_links {
            lappend tags [gumbo::extractText $tag_link]
        }
    }
    dict set post tags $tags
    
    $doc delete
    return $post
}

# Example: Product page scraper
proc scrape_product {html} {
    set doc [gumbo::parse $html]
    set root [$doc documentElement]
    
    set product [dict create]
    
    # Product name
    set h1_list [$root getElementsByTagName h1]
    if {[llength $h1_list] > 0} {
        dict set product name [[lindex $h1_list 0] textContent]
    }
    
    # Price (look for common price patterns)
    gumbo::walk $root {apply {{node} {
        if {[$node nodeType] eq "element"} {
            set class [$node getAttribute class]
            if {[string match "*price*" $class]} {
                upvar 1 product product
                dict set product price [gumbo::extractText $node]
            }
        }
    }}}
    
    # Description
    set desc_nodes [$root getElementsByClassName "description"]
    if {[llength $desc_nodes] > 0} {
        dict set product description [gumbo::extractText [lindex $desc_nodes 0]]
    }
    
    # Images
    set images [gumbo::extractImages $root]
    dict set product images $images
    
    # Specifications (look for tables or lists)
    set tables [$root getElementsByTagName table]
    if {[llength $tables] > 0} {
        set specs [dict create]
        set table [lindex $tables 0]
        set rows [$table getElementsByTagName tr]
        
        foreach row $rows {
            set cells [$row getElementsByTagName td]
            if {[llength $cells] >= 2} {
                set key [gumbo::extractText [lindex $cells 0]]
                set value [gumbo::extractText [lindex $cells 1]]
                dict set specs $key $value
            }
        }
        dict set product specifications $specs
    }
    
    $doc delete
    return $product
}

# Example: News feed scraper
proc scrape_news_feed {html} {
    set doc [gumbo::parse $html]
    set root [$doc documentElement]
    
    set articles [list]
    
    # Find article containers
    set article_nodes [$root getElementsByTagName article]
    
    foreach article_node $article_nodes {
        set article [dict create]
        
        # Title
        set h2_list [$article_node getElementsByTagName h2]
        if {[llength $h2_list] == 0} {
            set h2_list [$article_node getElementsByTagName h3]
        }
        if {[llength $h2_list] > 0} {
            set title_node [lindex $h2_list 0]
            dict set article title [gumbo::extractText $title_node]
            
            # Link (often in the title)
            set links [$title_node getElementsByTagName a]
            if {[llength $links] > 0} {
                dict set article url [[lindex $links 0] getAttribute href]
            }
        }
        
        # Summary/excerpt
        set p_list [$article_node getElementsByTagName p]
        if {[llength $p_list] > 0} {
            dict set article summary [gumbo::extractText [lindex $p_list 0]]
        }
        
        # Date
        set time_list [$article_node getElementsByTagName time]
        if {[llength $time_list] > 0} {
            dict set article date [[lindex $time_list 0] textContent]
        }
        
        lappend articles $article
    }
    
    $doc delete
    return $articles
}

# Example: Form analyzer
proc analyze_form {html} {
    set doc [gumbo::parse $html]
    set root [$doc documentElement]
    
    set forms [list]
    set form_nodes [$root getElementsByTagName form]
    
    foreach form_node $form_nodes {
        set form [dict create]
        
        # Form attributes
        dict set form action [$form_node getAttribute action]
        dict set form method [$form_node getAttribute method]
        dict set form id [$form_node getAttribute id]
        
        # Find all inputs
        set inputs [list]
        set input_nodes [$form_node getElementsByTagName input]
        
        foreach input $input_nodes {
            set input_info [dict create]
            dict set input_info type [$input getAttribute type]
            dict set input_info name [$input getAttribute name]
            dict set input_info id [$input getAttribute id]
            dict set input_info value [$input getAttribute value]
            dict set input_info required [$input hasAttribute required]
            lappend inputs $input_info
        }
        dict set form inputs $inputs
        
        # Find textareas
        set textareas [list]
        set textarea_nodes [$form_node getElementsByTagName textarea]
        foreach textarea $textarea_nodes {
            lappend textareas [dict create \
                name [$textarea getAttribute name] \
                id [$textarea getAttribute id]]
        }
        dict set form textareas $textareas
        
        # Find selects
        set selects [list]
        set select_nodes [$form_node getElementsByTagName select]
        foreach select $select_nodes {
            set select_info [dict create]
            dict set select_info name [$select getAttribute name]
            dict set select_info id [$select getAttribute id]
            
            set options [list]
            set option_nodes [$select getElementsByTagName option]
            foreach option $option_nodes {
                lappend options [dict create \
                    value [$option getAttribute value] \
                    text [gumbo::extractText $option]]
            }
            dict set select_info options $options
            lappend selects $select_info
        }
        dict set form selects $selects
        
        lappend forms $form
    }
    
    $doc delete
    return $forms
}

# Demo with sample HTML
puts "TclGumbo Advanced Scraping Examples"
puts "===================================\n"

# Demo 1: Blog post
puts "Demo 1: Blog Post Scraper"
puts "--------------------------"
set blog_html {
    <html>
    <body>
        <article>
            <h1>Introduction to Web Scraping with TCL</h1>
            <div class="byline">By John Doe</div>
            <time datetime="2024-01-15">January 15, 2024</time>
            <div class="post-content">
                <p>Web scraping is a powerful technique for extracting data from websites.</p>
                <p>With TclGumbo, you can easily parse HTML and extract the information you need.</p>
                <img src="scraping.jpg" alt="Web Scraping Diagram">
            </div>
            <div class="tags">
                <a href="/tag/tcl">TCL</a>
                <a href="/tag/scraping">Web Scraping</a>
            </div>
        </article>
    </body>
    </html>
}

set post [scrape_blog_post $blog_html]
puts "Title: [dict get $post title]"
puts "Author: [dict get $post author]"
puts "Date: [dict get $post date]"
puts "Tags: [dict get $post tags]"
puts "Content length: [string length [dict get $post content]] characters"
puts ""

# Demo 2: News feed
puts "Demo 2: News Feed Scraper"
puts "-------------------------"
set news_html {
    <html>
    <body>
        <article>
            <h2><a href="/article/1">Breaking News: TCL 9.0 Released</a></h2>
            <time>2024-01-20</time>
            <p>The TCL community celebrates the release of version 9.0...</p>
        </article>
        <article>
            <h2><a href="/article/2">New HTML Parser Package Available</a></h2>
            <time>2024-01-19</time>
            <p>TclGumbo brings HTML5 parsing capabilities to TCL...</p>
        </article>
    </body>
    </html>
}

set articles [scrape_news_feed $news_html]
puts "Found [llength $articles] articles:"
foreach article $articles {
    puts "  - [dict get $article title]"
    puts "    URL: [dict get $article url]"
    puts "    Date: [dict get $article date]"
}
puts ""

# Demo 3: Form analyzer
puts "Demo 3: Form Analyzer"
puts "---------------------"
set form_html {
    <html>
    <body>
        <form action="/submit" method="POST" id="contact-form">
            <input type="text" name="name" id="name" required>
            <input type="email" name="email" id="email" required>
            <textarea name="message" id="message"></textarea>
            <select name="topic" id="topic">
                <option value="general">General Inquiry</option>
                <option value="support">Technical Support</option>
            </select>
            <input type="submit" value="Send">
        </form>
    </body>
    </html>
}

set forms [analyze_form $form_html]
puts "Found [llength $forms] form(s):"
foreach form $forms {
    puts "  Action: [dict get $form action]"
    puts "  Method: [dict get $form method]"
    puts "  Inputs: [llength [dict get $form inputs]]"
    puts "  Textareas: [llength [dict get $form textareas]]"
    puts "  Selects: [llength [dict get $form selects]]"
}

puts "\nAll demos completed successfully!"
