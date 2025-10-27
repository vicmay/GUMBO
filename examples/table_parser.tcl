#!/usr/bin/env tclsh
#
# Example: Parse HTML tables into TCL data structures
#
lappend auto_path [pwd]
package require Tclgumbo

proc parse_table {table_node} {
    set rows [list]
    
    # Get all rows
    set tr_elements [$table_node getElementsByTagName tr]
    
    foreach tr $tr_elements {
        set row [list]
        
        # Get header cells (th)
        set th_elements [$tr getElementsByTagName th]
        foreach th $th_elements {
            lappend row [$th textContent]
        }
        
        # Get data cells (td)
        set td_elements [$tr getElementsByTagName td]
        foreach td $td_elements {
            lappend row [$td textContent]
        }
        
        if {[llength $row] > 0} {
            lappend rows $row
        }
    }
    
    return $rows
}

proc print_table {rows} {
    set col_widths [list]
    
    # Calculate column widths
    foreach row $rows {
        for {set i 0} {$i < [llength $row]} {incr i} {
            set cell [lindex $row $i]
            set width [string length $cell]
            
            if {$i >= [llength $col_widths]} {
                lappend col_widths $width
            } elseif {$width > [lindex $col_widths $i]} {
                lset col_widths $i $width
            }
        }
    }
    
    # Print separator
    proc print_separator {widths} {
        puts -nonewline "+"
        foreach width $widths {
            puts -nonewline [string repeat "-" [expr {$width + 2}]]
            puts -nonewline "+"
        }
        puts ""
    }
    
    # Print rows
    set first 1
    foreach row $rows {
        if {$first} {
            print_separator $col_widths
            set first 0
        }
        
        puts -nonewline "|"
        for {set i 0} {$i < [llength $row]} {incr i} {
            set cell [lindex $row $i]
            set width [lindex $col_widths $i]
            puts -nonewline [format " %-*s |" $width $cell]
        }
        puts ""
        
        # Print separator after first row (header)
        if {[lindex $rows 0] eq $row} {
            print_separator $col_widths
        }
    }
    print_separator $col_widths
}

# Sample HTML with a table
set html {
    <html>
    <body>
        <h1>Employee Directory</h1>
        <table>
            <thead>
                <tr>
                    <th>Name</th>
                    <th>Department</th>
                    <th>Email</th>
                </tr>
            </thead>
            <tbody>
                <tr>
                    <td>John Doe</td>
                    <td>Engineering</td>
                    <td>john@example.com</td>
                </tr>
                <tr>
                    <td>Jane Smith</td>
                    <td>Marketing</td>
                    <td>jane@example.com</td>
                </tr>
                <tr>
                    <td>Bob Johnson</td>
                    <td>Sales</td>
                    <td>bob@example.com</td>
                </tr>
            </tbody>
        </table>
    </body>
    </html>
}

# Parse HTML
set doc [gumbo::parse $html]
set root [$doc documentElement]

# Find all tables
set tables [$root getElementsByTagName table]

puts "Found [llength $tables] table(s)\n"

foreach table $tables {
    set rows [parse_table $table]
    print_table $rows
    puts ""
}

# Clean up
$doc delete
