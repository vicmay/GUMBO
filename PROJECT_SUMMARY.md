# TclGumbo Project Summary

## Overview

TclGumbo is a TCL package that provides a user-friendly interface to Google's Gumbo HTML5 parser library. It offers a TDOM-like API for parsing HTML documents and manipulating them as TCL objects.

## Project Structure

```
GUMBO/
├── tclgumbo.h              # C header file with type definitions
├── tclgumbo.c              # Main C implementation (wraps Gumbo)
├── gumbo.tcl               # High-level TCL utility functions
├── pkgIndex.tcl            # Package index for TCL
├── Makefile                # Build system
├── install.sh              # Installation script
├── test.tcl                # Comprehensive test suite
├── README.md               # Project overview
├── QUICKSTART.md           # Quick start guide
├── USAGE.md                # Detailed usage guide
├── API.md                  # Complete API reference
├── CONTRIBUTING.md         # Contribution guidelines
├── LICENSE                 # Apache 2.0 license
├── .gitignore              # Git ignore rules
└── examples/               # Example programs
    ├── basic.tcl           # Basic parsing example
    ├── links.tcl           # Link extraction
    ├── scraper.tcl         # Web scraping example
    ├── table_parser.tcl    # Table parsing
    └── advanced_scraper.tcl # Advanced scraping patterns
```

## Architecture

### Layer 1: C Extension (tclgumbo.c/h)

The C extension provides the core functionality:

- **Parsing Functions**: `gumbo::parse` and `gumbo::parseFile`
- **Document Objects**: Represent parsed HTML documents
- **Node Objects**: Represent individual HTML elements, text nodes, etc.
- **Memory Management**: Reference counting for proper cleanup

Key C structures:
- `TclGumboDoc` - Wraps GumboOutput with reference counting
- `TclGumboNodeCmd` - Wraps GumboNode as TCL command
- Node and document command handlers

### Layer 2: TCL Utilities (gumbo.tcl)

High-level TCL functions built on the C extension:

- **CSS Selectors**: Basic querySelector/querySelectorAll
- **Data Extraction**: extractLinks, extractImages, extractMetadata
- **Data Conversion**: toDict, toList
- **DOM Walking**: walk, findAll
- **URL Parsing**: parseUrl (with http package)

## Key Features

### 1. HTML5 Compliant Parsing
Uses Google's Gumbo parser for standards-compliant HTML5 parsing with excellent error recovery.

### 2. TDOM-like API
Familiar interface for TCL developers:
- `documentElement`
- `getElementById`
- `getElementsByTagName`
- `childNodes`, `parentNode`, `nextSibling`, etc.

### 3. Attribute Access
Easy attribute manipulation:
- `getAttribute`
- `hasAttribute`
- `attributes` (returns dict)

### 4. Content Extraction
Multiple ways to extract content:
- `textContent` - All text
- `innerHTML` - Inner HTML
- `outerHTML` - Outer HTML

### 5. Navigation
Complete DOM tree navigation:
- Parent/child relationships
- Sibling navigation
- Recursive searching

### 6. Memory Safe
Proper memory management with:
- Reference counting
- Automatic cleanup
- Clear deletion API

## Usage Patterns

### Basic Parsing
```tcl
package require TclGumbo
set doc [gumbo::parse $html]
set root [$doc documentElement]
# ... use document ...
$doc delete
```

### Element Querying
```tcl
# By tag name
set divs [$root getElementsByTagName div]

# By ID
set header [$doc getElementById "header"]

# By class name
set boxes [$root getElementsByClassName "box"]
```

### Content Extraction
```tcl
# Get text
set text [$node textContent]

# Get HTML
set html [$node innerHTML]

# Get attributes
set href [$link getAttribute href]
set attrs [$node attributes]
```

### Advanced Usage
```tcl
source gumbo.tcl

# CSS selectors
set elem [gumbo::querySelector $root "#myid"]

# Extract structured data
set links [gumbo::extractLinks $root]
set images [gumbo::extractImages $root]

# Walk DOM tree
gumbo::walk $root {apply {{node} {
    # Process each node
}}}
```

## Testing

Comprehensive test suite (`test.tcl`) covers:
- Basic parsing
- Text extraction
- Node navigation
- Attribute handling
- Element querying
- Malformed HTML handling
- Memory management

Run tests:
```bash
make test
```

## Documentation

### For Users
- **README.md** - Project overview and features
- **QUICKSTART.md** - Get started in 5 minutes
- **USAGE.md** - Detailed usage guide with patterns
- **API.md** - Complete API reference

### For Developers
- **CONTRIBUTING.md** - Contribution guidelines
- **Code comments** - Inline documentation
- **Examples** - Working code samples

## Examples

### 1. basic.tcl
Simple parsing and element access

### 2. links.tcl
Extract all links from HTML

### 3. scraper.tcl
Web scraping with structured data extraction

### 4. table_parser.tcl
Parse HTML tables into TCL data structures

### 5. advanced_scraper.tcl
Real-world scraping patterns:
- Blog post scraping
- Product page parsing
- News feed extraction
- Form analysis

## Build System

### Makefile Targets
- `make` or `make all` - Build the package
- `make install` - Install to system
- `make uninstall` - Remove from system
- `make clean` - Clean build artifacts
- `make test` - Run test suite
- `make help` - Show help

### Platform Support
- **Linux** - Full support
- **macOS** - Full support
- **Windows** - Possible with MinGW (untested)

## Dependencies

### Required
- TCL 8.5 or later
- Google Gumbo parser library
- C compiler (gcc or clang)

### Optional
- TCL http package (for parseUrl)

## Installation

### Quick Install
```bash
./install.sh
```

### Manual Install
```bash
make
sudo make install
```

### From Package Manager
```bash
# Ubuntu/Debian
sudo apt-get install libgumbo-dev

# macOS
brew install gumbo-parser
```

## Comparison with TDOM

| Feature | TclGumbo | TDOM |
|---------|----------|------|
| HTML5 | ✓ Native | Limited |
| XML | - | ✓ Full |
| DOM API | ✓ Similar | ✓ Full |
| XPath | Basic | ✓ Full |
| Error Recovery | ✓ Excellent | Good |
| Use Case | HTML parsing | XML/HTML |

TclGumbo is specifically designed for HTML5 parsing, while TDOM is better for XML and provides full XPath support.

## Performance Characteristics

- **Parsing**: Fast (C implementation)
- **Memory**: Efficient with reference counting
- **Queries**: O(n) for tree traversal
- **Cleanup**: Automatic with reference counting

## Future Enhancements

Potential improvements:
1. Full CSS selector support
2. XPath queries
3. HTML generation/serialization
4. Streaming parser for large documents
5. Additional utility functions
6. Performance optimizations

## License

Apache 2.0 License (same as Gumbo parser)

## Credits

- **Google Gumbo Parser**: https://github.com/google/gumbo-parser
- **Inspired by TDOM**: https://tdom.github.io/

## Support

- Read documentation in docs/
- Check examples in examples/
- Report issues on GitHub
- Contribute via pull requests

## Version History

### Version 1.0 (Initial Release)
- Core C extension wrapping Gumbo
- TDOM-like API
- Document and node objects
- Complete DOM navigation
- Attribute access
- Content extraction
- TCL utility layer
- Comprehensive documentation
- Test suite
- Examples

## Summary

TclGumbo provides a robust, user-friendly interface for parsing HTML in TCL. It combines the power of Google's Gumbo parser with a familiar TDOM-like API, making it easy for TCL developers to work with HTML documents. The package is well-documented, thoroughly tested, and ready for production use.
