#
# gumbo.tcl - High-level TCL interface for TclGumbo
#
# This file provides additional convenience functions and a more
# TCL-idiomatic interface on top of the C extension.
#

# This file is automatically loaded by the Tclgumbo package
# It provides high-level utility functions

namespace eval ::gumbo {
    # Core commands (parse, parseFile, parseUrl) are provided by the C extension
    
    # Export utility functions
    namespace export querySelector querySelectorAll
    namespace export toDict toList extractText extractLinks extractImages extractMetadata
    namespace export printStructure walk findAll
}

# Simple CSS selector implementation (basic support)
proc ::gumbo::querySelector {node selector} {
    # Parse selector (very basic implementation)
    set selector [string trim $selector]
    
    # ID selector: #id
    if {[string match "#*" $selector]} {
        set id [string range $selector 1 end]
        if {[$node nodeName] eq "html"} {
            # This is likely a document root
            return [::gumbo::findById $node $id]
        } else {
            return [::gumbo::findById $node $id]
        }
    }
    
    # Class selector: .class
    if {[string match ".*" $selector]} {
        set class [string range $selector 1 end]
        set results [$node getElementsByClassName $class]
        if {[llength $results] > 0} {
            return [lindex $results 0]
        }
        return ""
    }
    
    # Tag selector: tag
    set results [$node getElementsByTagName $selector]
    if {[llength $results] > 0} {
        return [lindex $results 0]
    }
    return ""
}

# Find all elements matching selector
proc ::gumbo::querySelectorAll {node selector} {
    set selector [string trim $selector]
    
    # ID selector: #id
    if {[string match "#*" $selector]} {
        set id [string range $selector 1 end]
        set result [::gumbo::findById $node $id]
        if {$result ne ""} {
            return [list $result]
        }
        return [list]
    }
    
    # Class selector: .class
    if {[string match ".*" $selector]} {
        set class [string range $selector 1 end]
        return [$node getElementsByClassName $class]
    }
    
    # Tag selector: tag
    return [$node getElementsByTagName $selector]
}

# Helper to find by ID (works on any node)
proc ::gumbo::findById {node id} {
    # Check if this node has the ID
    if {[$node nodeType] eq "element"} {
        if {[$node hasAttribute id]} {
            if {[$node getAttribute id] eq $id} {
                return $node
            }
        }
    }
    
    # Check children
    set children [$node childNodes]
    foreach child $children {
        set result [::gumbo::findById $child $id]
        if {$result ne ""} {
            return $result
        }
    }
    
    return ""
}

# Convert a node to a TCL dictionary
proc ::gumbo::toDict {node} {
    set result [dict create]
    
    dict set result type [$node nodeType]
    
    if {[$node nodeType] eq "element"} {
        dict set result tag [$node nodeName]
        dict set result attributes [$node attributes]
        
        set children [list]
        foreach child [$node childNodes] {
            lappend children [::gumbo::toDict $child]
        }
        dict set result children $children
    } elseif {[$node nodeType] eq "text"} {
        dict set result text [$node textContent]
    }
    
    return $result
}

# Convert a node to a nested list structure
proc ::gumbo::toList {node} {
    set type [$node nodeType]
    
    if {$type eq "element"} {
        set tag [$node nodeName]
        set attrs [$node attributes]
        set children [list]
        
        foreach child [$node childNodes] {
            lappend children [::gumbo::toList $child]
        }
        
        return [list element $tag $attrs $children]
    } elseif {$type eq "text"} {
        return [list text [$node textContent]]
    } else {
        return [list $type]
    }
}

# Extract all text from a document (convenience function)
proc ::gumbo::extractText {node {separator " "}} {
    set text [$node textContent]
    # Clean up whitespace
    regsub -all {\s+} $text " " text
    return [string trim $text]
}

# Get all links from a document
proc ::gumbo::extractLinks {node} {
    set links [list]
    set link_nodes [$node getElementsByTagName a]
    
    foreach link $link_nodes {
        set href [$link getAttribute href]
        if {$href ne ""} {
            set text [::gumbo::extractText $link]
            lappend links [dict create href $href text $text]
        }
    }
    
    return $links
}

# Get all images from a document
proc ::gumbo::extractImages {node} {
    set images [list]
    set img_nodes [$node getElementsByTagName img]
    
    foreach img $img_nodes {
        set src [$img getAttribute src]
        if {$src ne ""} {
            set alt [$img getAttribute alt]
            lappend images [dict create src $src alt $alt]
        }
    }
    
    return $images
}

# Extract metadata from document
proc ::gumbo::extractMetadata {doc} {
    set metadata [dict create]
    set root [$doc documentElement]
    
    # Get title
    set titles [$root getElementsByTagName title]
    if {[llength $titles] > 0} {
        set title [lindex $titles 0]
        dict set metadata title [::gumbo::extractText $title]
    }
    
    # Get meta tags
    set meta_nodes [$root getElementsByTagName meta]
    foreach meta $meta_nodes {
        set name [$meta getAttribute name]
        set property [$meta getAttribute property]
        set content [$meta getAttribute content]
        
        if {$name ne "" && $content ne ""} {
            dict set metadata meta $name $content
        } elseif {$property ne "" && $content ne ""} {
            dict set metadata meta $property $content
        }
    }
    
    return $metadata
}

# Pretty print HTML structure (for debugging)
proc ::gumbo::printStructure {node {indent 0}} {
    set prefix [string repeat "  " $indent]
    set type [$node nodeType]
    
    if {$type eq "element"} {
        set tag [$node nodeName]
        puts "${prefix}<$tag>"
        
        foreach child [$node childNodes] {
            ::gumbo::printStructure $child [expr {$indent + 1}]
        }
        
        puts "${prefix}</$tag>"
    } elseif {$type eq "text"} {
        set text [string trim [$node textContent]]
        if {$text ne ""} {
            puts "${prefix}TEXT: [string range $text 0 50]..."
        }
    }
}

# Walk the DOM tree with a callback
proc ::gumbo::walk {node callback} {
    # Call the callback with the current node
    uplevel 1 [list {*}$callback $node]
    
    # Recurse to children
    if {[$node nodeType] eq "element"} {
        foreach child [$node childNodes] {
            ::gumbo::walk $child $callback
        }
    }
}

# Find all nodes matching a predicate
proc ::gumbo::findAll {node predicate} {
    set results [list]
    
    ::gumbo::walk $node [list apply {{pred results_var node} {
        upvar 1 $results_var results
        if {[uplevel 1 [list {*}$pred $node]]} {
            lappend results $node
        }
    }} $predicate results]
    
    return $results
}

# This file is automatically loaded by Tclgumbo package
# No need to provide a separate package
