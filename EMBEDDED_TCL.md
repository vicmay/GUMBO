# Embedded TCL Utilities

## Overview

The TclGumbo package now has all TCL utility functions embedded directly in the C shared library. This means:

- **Single package** - Just `package require Tclgumbo` and you get everything
- **No external files** - The `gumbo.tcl` utilities are compiled into the `.so` file
- **Automatic loading** - Utility functions are available immediately after loading the package

## How It Works

1. **Build Time**: The `make_tcl_header.tcl` script converts `gumbo.tcl` into a C header file (`gumbo_tcl.h`) containing a static string array
2. **Compile Time**: The C code includes this header and the string is compiled into the shared library
3. **Load Time**: When the package initializes, it evaluates the embedded TCL script using `Tcl_Eval()`

## Build Process

```bash
make clean && make
```

This automatically:
1. Runs `make_tcl_header.tcl` to generate `gumbo_tcl.h` from `gumbo.tcl`
2. Compiles `tclgumbo.c` (which includes `gumbo_tcl.h`)
3. Links into `libtclgumbo.so`

## Usage

```tcl
package require Tclgumbo

# Core C commands work
set doc [gumbo::parse $html]

# TCL utility functions also work (automatically loaded)
set elem [gumbo::querySelector $root "#myid"]
set dict [gumbo::toDict $elem]
set text [gumbo::extractText $root]
```

## Available Utility Functions

All these are automatically available after `package require Tclgumbo`:

- `gumbo::querySelector` - Find first element matching CSS selector
- `gumbo::querySelectorAll` - Find all elements matching CSS selector  
- `gumbo::toDict` - Convert node to TCL dictionary
- `gumbo::toList` - Convert node to nested list
- `gumbo::extractText` - Get all text content
- `gumbo::extractLinks` - Get all links from document
- `gumbo::extractImages` - Get all images from document
- `gumbo::extractMetadata` - Extract title and meta tags
- `gumbo::printStructure` - Pretty-print HTML structure
- `gumbo::walk` - Walk DOM tree with callback
- `gumbo::findAll` - Find all nodes matching predicate

## Implementation Details

### Generated Header Format

The `gumbo_tcl.h` file contains:

```c
/* Auto-generated from gumbo.tcl - DO NOT EDIT */
static const char gumbo_tcl_script[] = 
"namespace eval ::gumbo {\n"
"    namespace export querySelector querySelectorAll\n"
// ... rest of the script
;
```

### Initialization Code

In `tclgumbo.c`:

```c
/* Embedded TCL utility functions */
#include "gumbo_tcl.h"

int Tclgumbo_Init(Tcl_Interp *interp) {
    // ... register C commands ...
    
    /* Load embedded utility functions */
    Tcl_Eval(interp, gumbo_tcl_script);
    
    // ... provide package ...
}
```

## Benefits

1. **Simpler Distribution** - Single `.so` file contains everything
2. **No File Dependencies** - No need to find/source `gumbo.tcl` at runtime
3. **Faster Loading** - No file I/O, script is already in memory
4. **Cleaner Installation** - Just copy the `.so` and `pkgIndex.tcl`
5. **Version Consistency** - Utilities always match the C code version

## Maintenance

To modify the utility functions:

1. Edit `gumbo.tcl`
2. Run `make` (automatically regenerates `gumbo_tcl.h`)
3. The new utilities are embedded in the library

**Note**: Comments in `gumbo.tcl` are stripped during embedding to reduce size.

## File Size

- `gumbo.tcl`: ~9 KB (source with comments)
- `gumbo_tcl.h`: ~6 KB (generated, comments removed)
- `libtclgumbo.so`: ~28 KB (includes embedded script)

The embedded script adds minimal overhead to the shared library.
