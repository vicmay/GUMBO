# TclGumbo Quick Start Guide

Get up and running with TclGumbo in 5 minutes!

## Installation

### Step 1: Install Dependencies

**Ubuntu/Debian:**
```bash
sudo apt-get update
sudo apt-get install build-essential tcl8.6-dev libgumbo-dev
```

**macOS:**
```bash
brew install tcl-tk gumbo-parser
```

### Step 2: Build and Install TclGumbo

```bash
cd /home/user/CascadeProjects/GUMBO
chmod +x install.sh
./install.sh
```

Or manually:
```bash
make
sudo make install
```

## Your First Program

Create a file called `hello.tcl`:

```tcl
#!/usr/bin/env tclsh
package require TclGumbo

# Parse some HTML
set html {
    <html>
    <body>
        <h1>Hello, TclGumbo!</h1>
        <p>This is my first HTML parsing program.</p>
    </body>
    </html>
}

# Parse the HTML
set doc [gumbo::parse $html]

# Get the root element
set root [$doc documentElement]

# Find the h1 element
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
Hello, TclGumbo!
```

## Common Tasks

### Parse an HTML File

```tcl
package require TclGumbo

set doc [gumbo::parseFile "index.html"]
set root [$doc documentElement]

# Find all links
set links [$root getElementsByTagName a]
foreach link $links {
    puts "Link: [$link getAttribute href]"
}

$doc delete
```

### Extract All Text

```tcl
package require TclGumbo

set html {<html><body><p>Hello</p><p>World</p></body></html>}
set doc [gumbo::parse $html]
set root [$doc documentElement]

puts [$root textContent]  ;# Outputs: HelloWorld

$doc delete
```

### Find Elements by ID

```tcl
package require TclGumbo

set html {<html><body><div id="main">Content</div></body></html>}
set doc [gumbo::parse $html]

set main [$doc getElementById "main"]
if {$main ne ""} {
    puts [$main textContent]
}

$doc delete
```

### Find Elements by Class

```tcl
package require TclGumbo

set html {<html><body><div class="box">Box 1</div><div class="box">Box 2</div></body></html>}
set doc [gumbo::parse $html]
set root [$doc documentElement]

set boxes [$root getElementsByClassName "box"]
foreach box $boxes {
    puts [$box textContent]
}

$doc delete
```

### Get Attributes

```tcl
package require TclGumbo

set html {<html><body><a href="http://example.com" class="link">Click</a></body></html>}
set doc [gumbo::parse $html]
set root [$doc documentElement]

set links [$root getElementsByTagName a]
set link [lindex $links 0]

puts "href: [$link getAttribute href]"
puts "class: [$link getAttribute class]"
puts "All attrs: [$link attributes]"

$doc delete
```

## Next Steps

1. **Read the full documentation**: See [USAGE.md](USAGE.md) for detailed API documentation
2. **Try the examples**: Check out the `examples/` directory for more complex use cases
3. **Run the tests**: `make test` to see all features in action

## Troubleshooting

### Package not found
```tcl
lappend auto_path /usr/local/lib/TclGumbo1.0
package require TclGumbo
```

### Build errors
Make sure you have:
- A C compiler (gcc or clang)
- TCL development headers
- Gumbo library installed

### Memory issues
Always call `$doc delete` when done with a document!

## Getting Help

- Read [README.md](README.md) for overview
- Read [USAGE.md](USAGE.md) for detailed documentation
- Check [examples/](examples/) for code samples
- Report issues on GitHub

Happy parsing! 🎉
