# TclGumbo - TCL Binding for Google's Gumbo HTML5 Parser

TclGumbo is a TCL package that provides a user-friendly interface to Google's Gumbo HTML5 parser library. It offers a TDOM-like API for parsing HTML documents and manipulating them as TCL objects.

## Features

- **HTML5 Compliant**: Uses Google's Gumbo parser for standards-compliant HTML5 parsing
- **TDOM-like Interface**: Familiar API for TCL developers who have used TDOM
- **DOM Tree Navigation**: Easy traversal of parsed HTML documents
- **Node Manipulation**: Query and extract data from HTML elements
- **Attribute Access**: Simple attribute retrieval and inspection
- **Text Extraction**: Extract text content from nodes
- **XPath-like Queries**: Find elements by tag name, class, id, etc.

## Installation

### Prerequisites

- TCL 8.5 or later
- C compiler (gcc or clang)
- Google's Gumbo parser library

### Building from Source

```bash
# Install Gumbo library first (if not already installed)
# On Ubuntu/Debian:
sudo apt-get install libgumbo-dev

# On macOS with Homebrew:
brew install gumbo-parser

# Build the package
cd /home/user/CascadeProjects/GUMBO
make
sudo make install
```

**Note**: The package includes embedded TCL utility functions - no external files needed! See [EMBEDDED_TCL.md](EMBEDDED_TCL.md) for details.

## Quick Start

```tcl
package require TclGumbo

# Parse HTML from string
set doc [gumbo::parse "<html><body><h1>Hello World</h1></body></html>"]

# Get the root element
set root [$doc documentElement]

# Find elements by tag name
set h1_list [$root getElementsByTagName h1]
set h1 [lindex $h1_list 0]

# Get text content
puts [$h1 textContent]  ;# Outputs: Hello World

# Clean up
$doc delete
```

## API Documentation

### Main Commands

#### `gumbo::parse html_string`
Parses an HTML string and returns a document object.

#### `gumbo::parseFile filename`
Parses an HTML file and returns a document object.

#### `gumbo::parseUrl url`
Fetches HTML from a URL and returns a document object. Supports both HTTP and HTTPS (requires tcl-tls package for HTTPS). Uses TCL's built-in http package.

### Document Object Methods

- `$doc documentElement` - Returns the root element (usually `<html>`)
- `$doc getElementById id` - Find element by ID
- `$doc getElementsByTagName tagname` - Find all elements with given tag name
- `$doc baseUrl` - Returns the base URL (set by `parseUrl`, empty otherwise)
- `$doc delete` - Free the document and all associated memory

### Element Object Methods

- `$elem nodeName` - Returns the tag name
- `$elem nodeType` - Returns the node type (element, text, comment, etc.)
- `$elem getAttribute attrname` - Get attribute value
- `$elem hasAttribute attrname` - Check if attribute exists
- `$elem attributes` - Get all attributes as a dict
- `$elem textContent` - Get all text content (recursively)
- `$elem innerHTML` - Get inner HTML as string
- `$elem outerHTML` - Get outer HTML as string
- `$elem childNodes` - Get list of child nodes
- `$elem firstChild` - Get first child node
- `$elem lastChild` - Get last child node
- `$elem parentNode` - Get parent node
- `$elem nextSibling` - Get next sibling node
- `$elem previousSibling` - Get previous sibling node
- `$elem getElementsByTagName tagname` - Find descendant elements by tag
- `$elem getElementsByClassName classname` - Find elements by class name
- `$elem querySelector selector` - Find first element matching selector

## Examples

### Example 1: Parse and Extract Data

```tcl
package require TclGumbo

set html {
    <html>
    <head><title>My Page</title></head>
    <body>
        <div class="content">
            <h1>Welcome</h1>
            <p>This is a paragraph.</p>
        </div>
    </body>
    </html>
}

set doc [gumbo::parse $html]
set root [$doc documentElement]

# Get title
set title_list [$root getElementsByTagName title]
if {[llength $title_list] > 0} {
    set title [lindex $title_list 0]
    puts "Title: [$title textContent]"
}

# Get all paragraphs
set paragraphs [$root getElementsByTagName p]
foreach p $paragraphs {
    puts "Paragraph: [$p textContent]"
}

$doc delete
```

### Example 2: Extract Links

```tcl
package require TclGumbo

set html {
    <html><body>
        <a href="http://example.com">Example</a>
        <a href="http://test.com">Test</a>
    </body></html>
}

set doc [gumbo::parse $html]
set root [$doc documentElement]

set links [$root getElementsByTagName a]
foreach link $links {
    set href [$link getAttribute href]
    set text [$link textContent]
    puts "$text -> $href"
}

$doc delete
```

### Example 3: Parse HTML File

```tcl
package require TclGumbo

set doc [gumbo::parseFile "index.html"]
set root [$doc documentElement]

# Find element by ID
set header [$doc getElementById "header"]
if {$header ne ""} {
    puts "Header: [$header textContent]"
}

$doc delete
```

### Example 4: Scrape a Website

```tcl
package require TclGumbo

# Fetch and parse a website (supports HTTPS!)
set doc [gumbo::parseUrl "https://example.com"]
set root [$doc documentElement]

# Get title
set titles [$root getElementsByTagName title]
if {[llength $titles] > 0} {
    puts "Title: [[lindex $titles 0] textContent]"
}

# Get all links
set links [$root getElementsByTagName a]
foreach link $links {
    set href [$link getAttribute href]
    set text [$link textContent]
    puts "$text -> $href"
}

$doc delete
```

## Comparison with TDOM

TclGumbo provides a similar interface to TDOM but is specifically designed for HTML5 parsing:

| Feature | TclGumbo | TDOM |
|---------|----------|------|
| HTML5 Parsing | ✓ (via Gumbo) | Limited |
| XML Parsing | - | ✓ |
| DOM API | ✓ | ✓ |
| XPath | Basic | Full |
| Performance | Fast | Fast |

## License

This package is released under the Apache 2.0 License (same as Gumbo parser).

## Contributing

Contributions are welcome! Please submit issues and pull requests on GitHub.

## Credits

- Google's Gumbo Parser: https://github.com/google/gumbo-parser
- Inspired by TDOM: https://tdom.github.io/
