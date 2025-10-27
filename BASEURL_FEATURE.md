# baseUrl Feature

## Overview

The `baseUrl` feature automatically stores the source URL when using `gumbo::parseUrl`, making it easy to resolve relative URLs found in the HTML.

## Usage

### Getting the Base URL

```tcl
load ./libtclgumbo.so

# Parse from URL
set doc [gumbo::parseUrl "https://example.com/page/index.html"]

# Get the base URL
set baseUrl [$doc baseUrl]
puts $baseUrl  ;# Outputs: https://example.com/page/index.html
```

### Base URL by Parse Method

| Method | Base URL |
|--------|----------|
| `gumbo::parse` | Empty string (no URL) |
| `gumbo::parseFile` | Empty string (local file) |
| `gumbo::parseUrl` | The fetched URL |

### Resolving Relative URLs

When scraping websites, you often encounter relative URLs in `href` and `src` attributes. The base URL helps resolve these:

```tcl
proc resolve_url {base relative} {
    # Simple URL resolution
    if {[string match "http://*" $relative] || [string match "https://*" $relative]} {
        # Already absolute
        return $relative
    }
    
    if {[string match "//*" $relative]} {
        # Protocol-relative URL
        if {[string match "https://*" $base]} {
            return "https:$relative"
        } else {
            return "http:$relative"
        }
    }
    
    if {[string match "/*" $relative]} {
        # Absolute path - extract domain from base
        regexp {^(https?://[^/]+)} $base -> domain
        return "$domain$relative"
    }
    
    # Relative path - extract directory from base
    set base_dir [file dirname $base]
    return "$base_dir/$relative"
}

# Use it
set doc [gumbo::parseUrl "https://example.com/page/index.html"]
set baseUrl [$doc baseUrl]
set root [$doc documentElement]

set links [$root getElementsByTagName a]
foreach link $links {
    if {[$link hasAttribute href]} {
        set href [$link getAttribute href]
        set absolute [resolve_url $baseUrl $href]
        puts "Relative: $href"
        puts "Absolute: $absolute"
        puts ""
    }
}

$doc delete
```

## Examples

### Example 1: Extract All Absolute URLs

```tcl
proc extract_all_links {url} {
    set doc [gumbo::parseUrl $url]
    set baseUrl [$doc baseUrl]
    set root [$doc documentElement]
    
    set links [list]
    foreach link [$root getElementsByTagName a] {
        if {[$link hasAttribute href]} {
            set href [$link getAttribute href]
            set absolute [resolve_url $baseUrl $href]
            lappend links $absolute
        }
    }
    
    $doc delete
    return $links
}

# Use it
set all_links [extract_all_links "https://example.com"]
foreach link $all_links {
    puts $link
}
```

### Example 2: Download All Images

```tcl
proc extract_image_urls {url} {
    set doc [gumbo::parseUrl $url]
    set baseUrl [$doc baseUrl]
    set root [$doc documentElement]
    
    set images [list]
    foreach img [$root getElementsByTagName img] {
        if {[$img hasAttribute src]} {
            set src [$img getAttribute src]
            set absolute [resolve_url $baseUrl $src]
            lappend images $absolute
        }
    }
    
    $doc delete
    return $images
}

# Download all images
package require http

set image_urls [extract_image_urls "https://example.com"]
foreach img_url $image_urls {
    set filename [file tail $img_url]
    puts "Downloading $filename..."
    
    set token [http::geturl $img_url]
    set data [http::data $token]
    http::cleanup $token
    
    set fp [open $filename wb]
    puts -nonewline $fp $data
    close $fp
}
```

### Example 3: Recursive Web Crawler

```tcl
proc crawl {url {visited {}}} {
    if {[lsearch $visited $url] >= 0} {
        return $visited
    }
    
    lappend visited $url
    puts "Crawling: $url"
    
    if {[catch {
        set doc [gumbo::parseUrl $url]
        set baseUrl [$doc baseUrl]
        set root [$doc documentElement]
        
        set links [$root getElementsByTagName a]
        foreach link $links {
            if {[$link hasAttribute href]} {
                set href [$link getAttribute href]
                set absolute [resolve_url $baseUrl $href]
                
                # Only crawl same domain
                if {[string match "https://example.com/*" $absolute]} {
                    set visited [crawl $absolute $visited]
                }
            }
        }
        
        $doc delete
    } err]} {
        puts "Error crawling $url: $err"
    }
    
    return $visited
}

# Crawl a site
set visited [crawl "https://example.com"]
puts "\nVisited [llength $visited] pages"
```

## Implementation Details

### C Structure

```c
typedef struct {
    GumboOutput* output;
    int refcount;
    char* baseUrl;  /* Base URL for resolving relative links */
} TclGumboDoc;
```

### Memory Management

- The base URL is stored as a dynamically allocated string
- It's automatically freed when the document is deleted
- Only `parseUrl` sets the base URL; other methods leave it NULL

### API

```tcl
$doc baseUrl
```

Returns:
- The URL string if the document was created with `parseUrl`
- Empty string if created with `parse` or `parseFile`

## Advanced URL Resolution

For more robust URL resolution, consider using TCL's `uri` package:

```tcl
package require uri

proc resolve_url_robust {base relative} {
    set base_parts [uri::split $base]
    set resolved [uri::resolve $base $relative]
    return $resolved
}
```

Or use the `http` package's built-in resolution:

```tcl
package require http

proc resolve_url_http {base relative} {
    # http::geturl can resolve relative URLs
    return [http::formatQuery $base $relative]
}
```

## Benefits

1. **Automatic** - Base URL is stored automatically when using `parseUrl`
2. **Convenient** - No need to pass the URL around separately
3. **Correct** - Ensures you're resolving URLs relative to the correct base
4. **Flexible** - Returns empty string for non-URL sources

## Use Cases

- **Web Scraping** - Extract all links from a page
- **Web Crawling** - Follow links to crawl a site
- **Asset Download** - Download images, CSS, JS files
- **Link Checking** - Verify all links on a page
- **Site Mirroring** - Download entire websites

## Summary

The `baseUrl` feature makes it easy to work with relative URLs when scraping websites. It's automatically set by `parseUrl` and can be retrieved with `$doc baseUrl`.
