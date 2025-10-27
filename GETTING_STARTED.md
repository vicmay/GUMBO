# Getting Started with TclGumbo

Complete guide to get you from zero to productive with TclGumbo.

## What is TclGumbo?

TclGumbo is a TCL package that lets you parse HTML documents and work with them using a familiar DOM-like API, similar to TDOM. It's built on Google's Gumbo HTML5 parser, which means it handles real-world HTML gracefully, including malformed markup.

## Why TclGumbo?

- ✅ **HTML5 Compliant** - Uses Google's battle-tested Gumbo parser
- ✅ **TDOM-like API** - Familiar interface for TCL developers
- ✅ **Error Recovery** - Handles broken HTML gracefully
- ✅ **Easy to Use** - Simple, intuitive API
- ✅ **Well Documented** - Comprehensive docs and examples
- ✅ **Fast** - C implementation for performance

## Installation

### Step 1: Install Prerequisites

**Ubuntu/Debian:**
```bash
sudo apt-get update
sudo apt-get install build-essential tcl8.6-dev libgumbo-dev
```

**macOS:**
```bash
brew install tcl-tk gumbo-parser
```

**Other Linux:**
Check your package manager for `tcl-dev` and `libgumbo-dev` or `gumbo-parser`.

### Step 2: Build TclGumbo

```bash
cd /home/user/CascadeProjects/GUMBO
make
```

### Step 3: Install

```bash
sudo make install
```

Or use the automated installer:
```bash
chmod +x install.sh
./install.sh
```

### Step 4: Verify Installation

```bash
tclsh
% package require TclGumbo
1.0
% exit
```

If you see "1.0", you're ready to go!

## Your First Program

Let's parse some HTML and extract information.

### Example 1: Hello World

Create `hello.tcl`:

```tcl
#!/usr/bin/env tclsh
package require TclGumbo

# Some HTML
set html {
    <html>
    <body>
        <h1>Hello, World!</h1>
        <p>Welcome to TclGumbo.</p>
    </body>
    </html>
}

# Parse it
set doc [gumbo::parse $html]

# Get the root element
set root [$doc documentElement]

# Find the h1
set h1_list [$root getElementsByTagName h1]
set h1 [lindex $h1_list 0]

# Print the text
puts [$h1 textContent]

# Clean up
$doc delete
```

Run it:
```bash
chmod +x hello.tcl
./hello.tcl
```

Output:
```
Hello, World!
```

### Example 2: Extract All Links

Create `get_links.tcl`:

```tcl
#!/usr/bin/env tclsh
package require TclGumbo

set html {
    <html>
    <body>
        <a href="https://www.tcl.tk">TCL</a>
        <a href="https://github.com">GitHub</a>
    </body>
    </html>
}

set doc [gumbo::parse $html]
set root [$doc documentElement]

# Find all links
set links [$root getElementsByTagName a]

puts "Found [llength $links] links:"
foreach link $links {
    set href [$link getAttribute href]
    set text [$link textContent]
    puts "  $text -> $href"
}

$doc delete
```

Output:
```
Found 2 links:
  TCL -> https://www.tcl.tk
  GitHub -> https://github.com
```

### Example 3: Parse a File

Create `sample.html`:
```html
<!DOCTYPE html>
<html>
<head>
    <title>My Page</title>
</head>
<body>
    <h1>Welcome</h1>
    <p>This is a test page.</p>
</body>
</html>
```

Create `parse_file.tcl`:
```tcl
#!/usr/bin/env tclsh
package require TclGumbo

# Parse the file
set doc [gumbo::parseFile "sample.html"]
set root [$doc documentElement]

# Get title
set titles [$root getElementsByTagName title]
if {[llength $titles] > 0} {
    set title [lindex $titles 0]
    puts "Title: [$title textContent]"
}

# Get all text from body
set bodies [$root getElementsByTagName body]
if {[llength $bodies] > 0} {
    set body [lindex $bodies 0]
    puts "Body text: [$body textContent]"
}

$doc delete
```

## Core Concepts

### 1. Documents and Nodes

When you parse HTML, you get a **document object**:
```tcl
set doc [gumbo::parse $html]
```

The document contains **nodes** (elements, text, comments):
```tcl
set root [$doc documentElement]  ;# The <html> element
```

### 2. Finding Elements

**By tag name:**
```tcl
set paragraphs [$root getElementsByTagName p]
```

**By ID:**
```tcl
set header [$doc getElementById "header"]
```

**By class:**
```tcl
set boxes [$root getElementsByClassName "box"]
```

### 3. Navigating the Tree

**Children:**
```tcl
set children [$node childNodes]
set first [$node firstChild]
set last [$node lastChild]
```

**Parent:**
```tcl
set parent [$node parentNode]
```

**Siblings:**
```tcl
set next [$node nextSibling]
set prev [$node previousSibling]
```

### 4. Getting Content

**Text content:**
```tcl
set text [$node textContent]
```

**HTML content:**
```tcl
set inner [$node innerHTML]  ;# Children only
set outer [$node outerHTML]  ;# Including the node
```

### 5. Working with Attributes

**Get attribute:**
```tcl
set href [$link getAttribute href]
```

**Check if exists:**
```tcl
if {[$node hasAttribute id]} {
    puts "Has ID: [$node getAttribute id]"
}
```

**Get all attributes:**
```tcl
set attrs [$node attributes]
dict for {name value} $attrs {
    puts "$name = $value"
}
```

### 6. Memory Management

**Always clean up:**
```tcl
set doc [gumbo::parse $html]
# ... use document ...
$doc delete  ;# Important!
```

## Common Patterns

### Pattern 1: Extract All Text

```tcl
proc get_all_text {html} {
    set doc [gumbo::parse $html]
    set root [$doc documentElement]
    set text [$root textContent]
    $doc delete
    return $text
}
```

### Pattern 2: Find Element by ID

```tcl
proc find_by_id {html id} {
    set doc [gumbo::parse $html]
    set elem [$doc getElementById $id]
    
    if {$elem ne ""} {
        set result [$elem textContent]
    } else {
        set result ""
    }
    
    $doc delete
    return $result
}
```

### Pattern 3: Extract All Links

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

### Pattern 4: Parse Table

```tcl
proc parse_table {html} {
    set doc [gumbo::parse $html]
    set root [$doc documentElement]
    
    set tables [$root getElementsByTagName table]
    if {[llength $tables] == 0} {
        $doc delete
        return [list]
    }
    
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

## Advanced Features

### Using Utility Functions

Source the utility file for extra features:

```tcl
package require TclGumbo
source gumbo.tcl

# CSS selectors
set elem [gumbo::querySelector $root "#myid"]
set elems [gumbo::querySelectorAll $root ".myclass"]

# Extract structured data
set links [gumbo::extractLinks $root]
set images [gumbo::extractImages $root]
set metadata [gumbo::extractMetadata $doc]

# Walk the tree
gumbo::walk $root {apply {{node} {
    if {[$node nodeType] eq "element"} {
        puts [$node nodeName]
    }
}}}
```

## Best Practices

### ✅ DO

1. **Always call `$doc delete`**
   ```tcl
   set doc [gumbo::parse $html]
   # ... use it ...
   $doc delete
   ```

2. **Check if elements exist**
   ```tcl
   set elem [$doc getElementById "myid"]
   if {$elem ne ""} {
       # Use elem
   }
   ```

3. **Use error handling**
   ```tcl
   if {[catch {
       set doc [gumbo::parse $html]
       # ... process ...
       $doc delete
   } err]} {
       puts "Error: $err"
   }
   ```

### ❌ DON'T

1. **Don't forget to delete**
   ```tcl
   set doc [gumbo::parse $html]
   # ... use it ...
   # Forgot $doc delete - memory leak!
   ```

2. **Don't use nodes after deleting doc**
   ```tcl
   set doc [gumbo::parse $html]
   set node [...]
   $doc delete
   # Don't use $node here - it's invalid!
   ```

3. **Don't assume elements exist**
   ```tcl
   set elem [lindex [$root getElementsByTagName p] 0]
   # What if there are no <p> tags? Check first!
   ```

## Next Steps

Now that you understand the basics:

1. **Read the examples** - Check out `examples/` directory
2. **Try the test suite** - Run `make test` to see all features
3. **Read the API docs** - See `API.md` for complete reference
4. **Read usage patterns** - See `USAGE.md` for advanced patterns

## Quick Reference

### Parsing
```tcl
set doc [gumbo::parse $html]
set doc [gumbo::parseFile "file.html"]
```

### Finding Elements
```tcl
set root [$doc documentElement]
set elem [$doc getElementById "id"]
set elems [$root getElementsByTagName "tag"]
set elems [$root getElementsByClassName "class"]
```

### Navigation
```tcl
set children [$node childNodes]
set parent [$node parentNode]
set next [$node nextSibling]
```

### Content
```tcl
set text [$node textContent]
set html [$node innerHTML]
set attrs [$node attributes]
set value [$node getAttribute "attr"]
```

### Cleanup
```tcl
$doc delete
```

## Troubleshooting

### "Package TclGumbo not found"

Add to your auto_path:
```tcl
lappend auto_path /usr/local/lib/TclGumbo1.0
package require TclGumbo
```

### "Cannot find libgumbo"

Install Gumbo library:
```bash
# Ubuntu/Debian
sudo apt-get install libgumbo-dev

# macOS
brew install gumbo-parser
```

### Build Errors

Make sure you have:
- C compiler (gcc or clang)
- TCL development headers
- Gumbo library

## Getting Help

- **Documentation**: Read `README.md`, `USAGE.md`, `API.md`
- **Examples**: Check `examples/` directory
- **Tests**: Look at `test.tcl` for usage examples
- **Issues**: Report bugs on GitHub

## Summary

You now know how to:
- ✅ Install TclGumbo
- ✅ Parse HTML documents
- ✅ Find elements
- ✅ Extract content
- ✅ Navigate the DOM tree
- ✅ Work with attributes
- ✅ Clean up properly

Happy HTML parsing! 🎉
