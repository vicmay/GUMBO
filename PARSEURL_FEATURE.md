# parseUrl Feature

## Overview

Added `gumbo::parseUrl` command to fetch and parse HTML directly from URLs.

## Implementation

### Approach

Instead of using curl (which would require an external C library dependency), the implementation uses **TCL's built-in `http` package**. This provides several advantages:

1. **No additional dependencies** - The http package is included with TCL
2. **Pure TCL integration** - Seamlessly integrates with TCL's event loop
3. **Cross-platform** - Works on all platforms where TCL runs
4. **Simpler** - No need to link against libcurl or handle its complexity

### How It Works

The `gumbo::parseUrl` command:

1. Loads the `http` package (if not already loaded)
2. Uses `http::geturl` to fetch the URL
3. Extracts the HTML content with `http::data`
4. Cleans up the HTTP token with `http::cleanup`
5. Parses the HTML using Gumbo
6. Returns a document object (same as `parse` and `parseFile`)

### Code Location

- **C Implementation**: `tclgumbo.c` - `Gumbo_ParseUrlCmd()` function
- **Header**: `tclgumbo.h` - Function prototype
- **Registration**: `Tclgumbo_Init()` - Command registration

## Usage

### Basic Usage

```tcl
load ./libtclgumbo.so

# Fetch and parse a URL
set doc [gumbo::parseUrl "http://example.com"]
set root [$doc documentElement]

# Extract data
set title [[lindex [$root getElementsByTagName title] 0] textContent]
puts "Title: $title"

$doc delete
```

### Error Handling

```tcl
if {[catch {
    set doc [gumbo::parseUrl "http://example.com"]
    # ... process document ...
    $doc delete
} err]} {
    puts "Error: $err"
}
```

### Practical Example

```tcl
proc scrape_links {url} {
    set doc [gumbo::parseUrl $url]
    set root [$doc documentElement]
    
    set links [list]
    foreach link [$root getElementsByTagName a] {
        if {[$link hasAttribute href]} {
            lappend links [list \
                [$link textContent] \
                [$link getAttribute href]]
        }
    }
    
    $doc delete
    return $links
}

# Use it
set links [scrape_links "http://example.com"]
foreach link $links {
    lassign $link text href
    puts "$text -> $href"
}
```

## Features

- ✅ **Simple API** - Same interface as `parse` and `parseFile`
- ✅ **No external dependencies** - Uses TCL's http package
- ✅ **Automatic cleanup** - HTTP tokens are properly cleaned up
- ✅ **Error handling** - Returns TCL errors on failure
- ✅ **Memory safe** - Proper memory management

## Limitations

1. **HTTP only** - Uses TCL's http package which supports HTTP/HTTPS
2. **No advanced features** - For complex HTTP needs (cookies, sessions, etc.), use the http package directly first
3. **Synchronous** - Blocks until the page is fetched (TCL's http package supports async, but this command is synchronous for simplicity)
4. **Internet required** - Obviously requires network connectivity

## Advanced Usage

For more control over the HTTP request:

```tcl
package require http

# Custom HTTP request
set token [http::geturl $url \
    -timeout 10000 \
    -headers {User-Agent "MyBot/1.0"}]

set html [http::data $token]
http::cleanup $token

# Parse the HTML
set doc [gumbo::parse $html]
# ... process ...
$doc delete
```

## Testing

Test file: `test_parseurl.tcl`

```bash
./test_parseurl.tcl
```

Example output:
```
Testing gumbo::parseUrl
=======================

Fetching and parsing http://example.com ...

✓ Successfully fetched and parsed URL
  Document: ::gumbo::doc0

✓ Got root element: html

✓ Page title: 'Example Domain'

✓ Found 1 h1 element(s)
  H1: Example Domain

✓ Found 2 paragraph(s)
  First paragraph: This domain is for use in documentation examples...

✓ Found 1 link(s)
  Link: Learn more -> https://iana.org/domains/example

✓ Document cleaned up

================================
parseUrl test PASSED! ✓
================================
```

## Examples

New example file: `examples/web_scraper_url.tcl`

```bash
./examples/web_scraper_url.tcl http://example.com
```

## Documentation Updates

Updated files:
- `README.md` - Added parseUrl to main commands and examples
- `API.md` - Should be updated with full parseUrl documentation
- `USAGE.md` - Should include parseUrl usage patterns

## Why This Approach?

### Considered: libcurl

**Pros:**
- More features (FTP, SMTP, etc.)
- Better performance
- More control

**Cons:**
- External dependency
- More complex to build
- Platform-specific issues
- Overkill for simple HTML fetching

### Chosen: TCL http package

**Pros:**
- Already available with TCL
- No build dependencies
- Cross-platform
- Simple and sufficient for HTML scraping
- Integrates well with TCL ecosystem

**Cons:**
- Less features than curl
- HTTP/HTTPS only
- Synchronous by default in this implementation

## Future Enhancements

Possible improvements:

1. **Async version** - `gumbo::parseUrlAsync` with callback
2. **Options** - Pass http::geturl options (timeout, headers, etc.)
3. **HTTPS support** - Ensure TLS package is available
4. **Redirect handling** - Better control over redirects
5. **Error details** - Return HTTP status codes

## Conclusion

The `parseUrl` command provides a simple, dependency-free way to fetch and parse HTML from URLs. It's perfect for web scraping tasks and integrates seamlessly with the rest of the TclGumbo API.
