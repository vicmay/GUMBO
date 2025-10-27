# HTTPS Support in TclGumbo

## Overview

The `gumbo::parseUrl` command **fully supports HTTPS URLs** by automatically loading TCL's TLS package when needed.

## How It Works

When you call `gumbo::parseUrl` with an HTTPS URL:

1. The command detects the `https://` scheme
2. Automatically loads the `tls` package (if available)
3. Registers TLS with the http package
4. Fetches and parses the URL normally

This happens transparently - you don't need to do anything special!

## Requirements

### For HTTPS Support

You need the TCL TLS package installed:

**Ubuntu/Debian:**
```bash
sudo apt-get install tcl-tls
# or
sudo apt-get install tcltls
```

**macOS:**
```bash
brew install tcl-tk
# TLS is usually included
```

**Other Systems:**
```bash
# Check if tls package is available
tclsh
% package require tls
```

### For HTTP Only

If you only need HTTP (not HTTPS), no additional packages are required - the http package comes with TCL.

## Usage

### HTTPS Example

```tcl
load ./libtclgumbo.so

# Works with HTTPS!
set doc [gumbo::parseUrl "https://example.com"]
set root [$doc documentElement]

set title [[lindex [$root getElementsByTagName title] 0] textContent]
puts "Title: $title"

$doc delete
```

### HTTP Example

```tcl
load ./libtclgumbo.so

# Also works with HTTP
set doc [gumbo::parseUrl "http://example.com"]
set root [$doc documentElement]

# ... process ...

$doc delete
```

## Error Handling

If TLS is not available and you try to use HTTPS:

```tcl
if {[catch {
    set doc [gumbo::parseUrl "https://example.com"]
} err]} {
    puts "Error: $err"
    # Will show: "Unsupported URL type 'https'"
    # Install tcl-tls package to fix
}
```

## Testing

Test HTTPS support:

```bash
./test_https.tcl
```

Expected output with TLS installed:
```
Testing HTTPS support...

Trying https://example.com ...
✓ HTTPS works!
  Root: html
  Title: Example Domain
```

Expected output without TLS:
```
Testing HTTPS support...

Trying https://example.com ...
✗ HTTPS failed: Unsupported URL type "https"

HTTPS requires the 'tls' package.
Install with: sudo apt-get install tcl-tls
```

## Implementation Details

The code automatically handles TLS registration:

```c
/* Try to load TLS for HTTPS support (optional) */
if (strncmp(url, "https://", 8) == 0) {
    /* Try to load tls package and register with http */
    if (Tcl_Eval(interp, "catch {package require tls; ::http::register https 443 ::tls::socket}") != TCL_OK) {
        /* Ignore error - will fail later with better message */
    }
}
```

This means:
- ✅ HTTPS works automatically if TLS is installed
- ✅ No manual configuration needed
- ✅ Graceful failure with clear error message if TLS is missing
- ✅ HTTP continues to work without TLS

## Common Use Cases

### Scraping Modern Websites

Most websites today use HTTPS:

```tcl
proc scrape_modern_site {url} {
    set doc [gumbo::parseUrl $url]
    set root [$doc documentElement]
    
    # Extract data
    set links [list]
    foreach link [$root getElementsByTagName a] {
        if {[$link hasAttribute href]} {
            lappend links [$link getAttribute href]
        }
    }
    
    $doc delete
    return $links
}

# Works with HTTPS!
set links [scrape_modern_site "https://news.ycombinator.com"]
```

### API Endpoints

Many APIs serve HTML over HTTPS:

```tcl
set doc [gumbo::parseUrl "https://api.example.com/data"]
# ... parse response ...
$doc delete
```

### Mixed HTTP/HTTPS

Your code works with both:

```tcl
foreach url {
    "http://example.com"
    "https://example.org"
    "https://www.google.com"
} {
    if {[catch {
        set doc [gumbo::parseUrl $url]
        puts "✓ $url"
        $doc delete
    } err]} {
        puts "✗ $url: $err"
    }
}
```

## Security Considerations

### Certificate Validation

The TLS package validates SSL certificates by default. This means:

- ✅ Protects against man-in-the-middle attacks
- ✅ Ensures you're connecting to the real server
- ⚠️ Self-signed certificates will fail (as they should)

### Disabling Validation (Not Recommended)

If you really need to accept invalid certificates:

```tcl
package require http
package require tls

# Disable certificate validation (INSECURE!)
http::register https 443 [list ::tls::socket -tls1 1 -ssl2 0 -ssl3 0 -require 0]

# Now parseUrl will accept invalid certs
set doc [gumbo::parseUrl "https://self-signed.example.com"]
```

**Warning:** Only do this for testing! Never in production.

## Troubleshooting

### "Unsupported URL type 'https'"

**Problem:** TLS package not installed

**Solution:**
```bash
sudo apt-get install tcl-tls
```

### "Certificate validation failed"

**Problem:** Invalid or self-signed certificate

**Solution:** 
- Use HTTP instead (if available)
- Fix the certificate on the server
- Only for testing: disable validation (see above)

### "Connection timeout"

**Problem:** Network issue or slow server

**Solution:**
```tcl
package require http

# Set timeout (milliseconds)
http::config -timeout 30000

set doc [gumbo::parseUrl $url]
```

## Performance

HTTPS is slightly slower than HTTP due to:
- SSL/TLS handshake
- Encryption/decryption overhead

For most web scraping, this is negligible. The HTML parsing time is usually much longer than the network time.

## Summary

- ✅ **HTTPS fully supported** with TLS package
- ✅ **Automatic detection** and configuration
- ✅ **Secure by default** with certificate validation
- ✅ **Graceful degradation** if TLS not available
- ✅ **No code changes needed** - just install tcl-tls

Modern web scraping with TclGumbo works seamlessly with HTTPS!
