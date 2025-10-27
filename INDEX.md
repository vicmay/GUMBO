# TclGumbo Package Index

Quick reference guide to all files in the TclGumbo package.

## 📚 Documentation Files

### Getting Started
- **[README.md](README.md)** - Project overview, features, and introduction
- **[QUICKSTART.md](QUICKSTART.md)** - Get up and running in 5 minutes
- **[USAGE.md](USAGE.md)** - Detailed usage guide with examples and patterns

### Reference
- **[API.md](API.md)** - Complete API reference for all functions
- **[PROJECT_SUMMARY.md](PROJECT_SUMMARY.md)** - Comprehensive project overview

### Development
- **[CONTRIBUTING.md](CONTRIBUTING.md)** - Guidelines for contributing
- **[LICENSE](LICENSE)** - Apache 2.0 license

## 💻 Source Code Files

### Core Implementation
- **[tclgumbo.h](tclgumbo.h)** - C header file with type definitions and function prototypes
- **[tclgumbo.c](tclgumbo.c)** - Main C implementation wrapping Google's Gumbo parser
- **[gumbo.tcl](gumbo.tcl)** - High-level TCL utility functions and convenience wrappers

### Package Configuration
- **[pkgIndex.tcl](pkgIndex.tcl)** - TCL package index file

## 🔧 Build & Installation

- **[Makefile](Makefile)** - Build system for compiling and installing
- **[install.sh](install.sh)** - Automated installation script
- **[.gitignore](.gitignore)** - Git ignore rules

## 🧪 Testing

- **[test.tcl](test.tcl)** - Comprehensive test suite with 15+ tests

## 📖 Examples

All examples are in the `examples/` directory and are executable.

### Basic Examples
- **[examples/basic.tcl](examples/basic.tcl)** - Simple HTML parsing and element access
  - Parse HTML string
  - Get root element
  - Find elements by tag name
  - Extract text content

- **[examples/links.tcl](examples/links.tcl)** - Extract all links from HTML
  - Find all `<a>` tags
  - Get href attributes
  - Get link text

### Intermediate Examples
- **[examples/table_parser.tcl](examples/table_parser.tcl)** - Parse HTML tables
  - Extract table data
  - Format as TCL data structures
  - Pretty print tables

- **[examples/scraper.tcl](examples/scraper.tcl)** - Web scraping basics
  - Extract structured data
  - Get metadata
  - Find links and images
  - Parse page structure

### Advanced Examples
- **[examples/advanced_scraper.tcl](examples/advanced_scraper.tcl)** - Real-world scraping
  - Blog post scraper
  - Product page parser
  - News feed extractor
  - Form analyzer

## 🗂️ File Organization

```
GUMBO/
│
├── Documentation (8 files)
│   ├── README.md              - Start here
│   ├── QUICKSTART.md          - Quick start guide
│   ├── USAGE.md               - Usage guide
│   ├── API.md                 - API reference
│   ├── PROJECT_SUMMARY.md     - Project overview
│   ├── CONTRIBUTING.md        - Contribution guide
│   ├── LICENSE                - License
│   └── INDEX.md               - This file
│
├── Source Code (4 files)
│   ├── tclgumbo.h             - C header
│   ├── tclgumbo.c             - C implementation
│   ├── gumbo.tcl              - TCL utilities
│   └── pkgIndex.tcl           - Package index
│
├── Build System (3 files)
│   ├── Makefile               - Build system
│   ├── install.sh             - Install script
│   └── .gitignore             - Git ignore
│
├── Testing (1 file)
│   └── test.tcl               - Test suite
│
└── Examples (5 files)
    ├── basic.tcl              - Basic usage
    ├── links.tcl              - Link extraction
    ├── table_parser.tcl       - Table parsing
    ├── scraper.tcl            - Web scraping
    └── advanced_scraper.tcl   - Advanced patterns
```

## 📊 File Statistics

- **Total Files**: 21
- **Documentation**: 8 files (~50 KB)
- **Source Code**: 4 files (~33 KB)
- **Examples**: 5 files (~21 KB)
- **Build/Config**: 4 files (~5 KB)

## 🎯 Quick Navigation

### I want to...

**...get started quickly**
→ Read [QUICKSTART.md](QUICKSTART.md)

**...understand the API**
→ Read [API.md](API.md)

**...see examples**
→ Browse [examples/](examples/)

**...learn usage patterns**
→ Read [USAGE.md](USAGE.md)

**...contribute**
→ Read [CONTRIBUTING.md](CONTRIBUTING.md)

**...understand the architecture**
→ Read [PROJECT_SUMMARY.md](PROJECT_SUMMARY.md)

**...install the package**
→ Run `./install.sh` or read [README.md](README.md)

**...test the package**
→ Run `make test` or see [test.tcl](test.tcl)

## 🔍 Finding Specific Information

### API Functions

**Parsing:**
- `gumbo::parse` - Parse HTML string (API.md)
- `gumbo::parseFile` - Parse HTML file (API.md)
- `gumbo::parseUrl` - Parse from URL (API.md, gumbo.tcl)

**Document Methods:**
- `$doc documentElement` - Get root element (API.md)
- `$doc getElementById` - Find by ID (API.md)
- `$doc getElementsByTagName` - Find by tag (API.md)
- `$doc delete` - Clean up (API.md)

**Node Methods:**
- Navigation: childNodes, parentNode, nextSibling, etc. (API.md)
- Content: textContent, innerHTML, outerHTML (API.md)
- Attributes: getAttribute, hasAttribute, attributes (API.md)
- Queries: getElementsByTagName, getElementsByClassName (API.md)

**Utility Functions:**
- querySelector/querySelectorAll (API.md, gumbo.tcl)
- extractLinks, extractImages, extractMetadata (API.md, gumbo.tcl)
- walk, findAll (API.md, gumbo.tcl)

### Code Examples

**Basic parsing** → examples/basic.tcl
**Link extraction** → examples/links.tcl
**Table parsing** → examples/table_parser.tcl
**Web scraping** → examples/scraper.tcl
**Advanced patterns** → examples/advanced_scraper.tcl

### Implementation Details

**C extension** → tclgumbo.c, tclgumbo.h
**TCL utilities** → gumbo.tcl
**Memory management** → tclgumbo.c (reference counting)
**Node objects** → tclgumbo.c (GumboNode_Cmd)
**Document objects** → tclgumbo.c (GumboDoc_Cmd)

## 📝 Version Information

- **Package**: TclGumbo 1.0
- **License**: Apache 2.0
- **TCL Version**: 8.5+
- **Dependencies**: Google Gumbo Parser

## 🔗 External Resources

- **Gumbo Parser**: https://github.com/google/gumbo-parser
- **TDOM**: https://tdom.github.io/
- **TCL**: https://www.tcl.tk/
- **HTML5 Spec**: https://html.spec.whatwg.org/

---

**Last Updated**: 2024
**Maintainer**: TclGumbo Project
