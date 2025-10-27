# TclGumbo Usage Guide

This guide provides detailed information on how to use TclGumbo to parse and manipulate HTML documents in TCL.

## Table of Contents

1. [Basic Usage](#basic-usage)
2. [Parsing HTML](#parsing-html)
3. [Navigating the DOM](#navigating-the-dom)
4. [Querying Elements](#querying-elements)
5. [Working with Attributes](#working-with-attributes)
6. [Extracting Content](#extracting-content)
7. [Advanced Features](#advanced-features)
8. [Best Practices](#best-practices)

## Basic Usage

### Loading the Package

```tcl
package require TclGumbo
```

### Simple Example

```tcl
# Parse HTML
set html {<html><body><h1>Hello</h1></body></html>}
set doc [gumbo::parse $html]

# Get root element
set root [$doc documentElement]

# Find elements
set h1_list [$root getElementsByTagName h1]
set h1 [lindex $h1_list 0]

# Get text
puts [$h1 textContent]  ;# Outputs: Hello

# Clean up
$doc delete
```

## Parsing HTML

### Parse from String

```tcl
set html {<html><body>Content</body></html>}
set doc [gumbo::parse $html]
```

### Parse from File

```tcl
set doc [gumbo::parseFile "index.html"]
```

### Parse from URL (with utility functions)

```tcl
source gumbo.tcl
set doc [gumbo::parseUrl "http://example.com"]
```

## Navigating the DOM

### Document Methods

```tcl
# Get root element (usually <html>)
set root [$doc documentElement]

# Find element by ID
set elem [$doc getElementById "myid"]

# Find elements by tag name
set divs [$doc getElementsByTagName div]
```

### Node Navigation

```tcl
# Get child nodes
set children [$node childNodes]

# Get first/last child
set first [$node firstChild]
set last [$node lastChild]

# Get parent
set parent [$node parentNode]

# Get siblings
set next [$node nextSibling]
set prev [$node previousSibling]
```

### Node Information

```tcl
# Get node name (tag name for elements)
set tag [$node nodeName]

# Get node type
set type [$node nodeType]
# Returns: "element", "text", "comment", "whitespace", or "document"
```

## Querying Elements

### By Tag Name

```tcl
# Find all paragraphs
set paragraphs [$root getElementsByTagName p]

foreach p $paragraphs {
    puts [$p textContent]
}
```

### By ID

```tcl
# Find element with id="header"
set header [$doc getElementById "header"]

if {$header ne ""} {
    puts "Found header: [$header textContent]"
}
```

### By Class Name

```tcl
# Find all elements with class="highlight"
set highlighted [$root getElementsByClassName "highlight"]

foreach elem $highlighted {
    puts [$elem outerHTML]
}
```

### Using CSS Selectors (with utility functions)

```tcl
source gumbo.tcl

# Find first matching element
set elem [gumbo::querySelector $root "#myid"]
set elem [gumbo::querySelector $root ".myclass"]
set elem [gumbo::querySelector $root "div"]

# Find all matching elements
set elems [gumbo::querySelectorAll $root ".myclass"]
```

## Working with Attributes

### Get Attribute Value

```tcl
set href [$link getAttribute href]
set class [$div getAttribute class]
```

### Check if Attribute Exists

```tcl
if {[$node hasAttribute id]} {
    puts "Node has an ID"
}
```

### Get All Attributes

```tcl
set attrs [$node attributes]
# Returns a dictionary of attribute name-value pairs

dict for {name value} $attrs {
    puts "$name = $value"
}
```

## Extracting Content

### Text Content

```tcl
# Get all text content (recursively)
set text [$node textContent]
```

### HTML Content

```tcl
# Get inner HTML (children only)
set inner [$node innerHTML]

# Get outer HTML (including the node itself)
set outer [$node outerHTML]
```

### Clean Text Extraction (with utility functions)

```tcl
source gumbo.tcl

# Extract and clean text
set text [gumbo::extractText $node]
```

## Advanced Features

### Walking the DOM Tree

```tcl
source gumbo.tcl

# Walk all nodes with a callback
gumbo::walk $root {apply {{node} {
    if {[$node nodeType] eq "element"} {
        puts "Tag: [$node nodeName]"
    }
}}}
```

### Finding Nodes with Predicates

```tcl
source gumbo.tcl

# Find all nodes matching a condition
set results [gumbo::findAll $root {apply {{node} {
    expr {[$node nodeType] eq "element" && 
          [$node hasAttribute "data-custom"]}
}}}]
```

### Converting to Data Structures

```tcl
source gumbo.tcl

# Convert to dictionary
set dict [gumbo::toDict $node]

# Convert to list
set list [gumbo::toList $node]
```

### Extracting Structured Data

```tcl
source gumbo.tcl

# Extract all links
set links [gumbo::extractLinks $root]
foreach link $links {
    puts "[dict get $link text] -> [dict get $link href]"
}

# Extract all images
set images [gumbo::extractImages $root]
foreach img $images {
    puts "[dict get $img alt] -> [dict get $img src]"
}

# Extract metadata
set metadata [gumbo::extractMetadata $doc]
puts "Title: [dict get $metadata title]"
```

### Debugging

```tcl
source gumbo.tcl

# Print document structure
gumbo::printStructure $root
```

## Best Practices

### 1. Always Clean Up

Always call `$doc delete` when you're done with a document to free memory:

```tcl
set doc [gumbo::parse $html]
# ... use the document ...
$doc delete
```

### 2. Check for Empty Results

Always check if elements were found before using them:

```tcl
set links [$root getElementsByTagName a]
if {[llength $links] > 0} {
    set first_link [lindex $links 0]
    # ... use first_link ...
}
```

### 3. Handle Missing Attributes

Check if attributes exist before accessing them:

```tcl
if {[$node hasAttribute href]} {
    set href [$node getAttribute href]
} else {
    set href ""
}
```

### 4. Use Error Handling

Wrap parsing in error handling for robustness:

```tcl
if {[catch {
    set doc [gumbo::parse $html]
    # ... process document ...
    $doc delete
} err]} {
    puts "Error parsing HTML: $err"
}
```

### 5. Efficient Querying

Cache frequently accessed elements:

```tcl
set doc [gumbo::parse $html]
set root [$doc documentElement]

# Cache the body element
set body [lindex [$root getElementsByTagName body] 0]

# Now query within body instead of root
set paragraphs [$body getElementsByTagName p]
```

### 6. Memory Management

Be aware that node commands are tied to the document. Don't use node commands after deleting the document:

```tcl
set doc [gumbo::parse $html]
set root [$doc documentElement]
set node [lindex [$root getElementsByTagName p] 0]

$doc delete  ;# After this, $node command is invalid
# Don't use $node here!
```

## Common Patterns

### Extract All Links from a Page

```tcl
proc extract_links {html} {
    set doc [gumbo::parse $html]
    set root [$doc documentElement]
    
    set links [list]
    set link_nodes [$root getElementsByTagName a]
    
    foreach link $link_nodes {
        set href [$link getAttribute href]
        set text [$link textContent]
        if {$href ne ""} {
            lappend links [list $text $href]
        }
    }
    
    $doc delete
    return $links
}
```

### Parse a Table

```tcl
proc parse_table {html} {
    set doc [gumbo::parse $html]
    set root [$doc documentElement]
    
    set tables [$root getElementsByTagName table]
    set table [lindex $tables 0]
    
    set rows [list]
    set tr_nodes [$table getElementsByTagName tr]
    
    foreach tr $tr_nodes {
        set row [list]
        set td_nodes [$tr getElementsByTagName td]
        foreach td $td_nodes {
            lappend row [$td textContent]
        }
        if {[llength $row] > 0} {
            lappend rows $row
        }
    }
    
    $doc delete
    return $rows
}
```

### Extract Metadata

```tcl
proc get_page_info {html} {
    set doc [gumbo::parse $html]
    set root [$doc documentElement]
    
    set info [dict create]
    
    # Get title
    set titles [$root getElementsByTagName title]
    if {[llength $titles] > 0} {
        dict set info title [[lindex $titles 0] textContent]
    }
    
    # Get meta description
    set metas [$root getElementsByTagName meta]
    foreach meta $metas {
        if {[$meta getAttribute name] eq "description"} {
            dict set info description [$meta getAttribute content]
        }
    }
    
    $doc delete
    return $info
}
```

## Comparison with TDOM

| Feature | TclGumbo | TDOM |
|---------|----------|------|
| HTML5 Parsing | ✓ Native | Limited |
| XML Parsing | - | ✓ Full |
| DOM API | ✓ Similar | ✓ Full |
| XPath | Basic | ✓ Full |
| Memory Usage | Efficient | Efficient |
| Error Recovery | ✓ Excellent | Good |

TclGumbo is specifically designed for HTML5 parsing with excellent error recovery, making it ideal for parsing real-world web pages. TDOM is better suited for XML and provides full XPath support.

## Troubleshooting

### "Package TclGumbo not found"

Make sure the package is installed and in your TCL auto_path:

```tcl
lappend auto_path /usr/local/lib/TclGumbo1.0
package require TclGumbo
```

### "Cannot find libgumbo"

Install the Gumbo library:
- Ubuntu/Debian: `sudo apt-get install libgumbo-dev`
- macOS: `brew install gumbo-parser`

### Memory Leaks

Always call `$doc delete` when done with a document. Node commands are automatically cleaned up when the document is deleted.

## Further Reading

- [Gumbo Parser Documentation](https://github.com/google/gumbo-parser)
- [HTML5 Specification](https://html.spec.whatwg.org/)
- [TCL Documentation](https://www.tcl.tk/man/)
