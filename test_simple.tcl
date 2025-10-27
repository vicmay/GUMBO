#!/usr/bin/env tclsh

# Test the embedded script directly
set script [read [open "gumbo_tcl.h" r]]

# Remove the C header comment
regsub {/\* Auto-generated.*\*/\n\n} $script "" script

# Evaluate each line
eval $script

puts "Commands in ::gumbo namespace:"
foreach cmd [info commands ::gumbo::*] {
    puts "  $cmd"
}
