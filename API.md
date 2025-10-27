# TclGumbo API Reference

Complete API documentation for TclGumbo package.

## Table of Contents

- [Package Commands](#package-commands)
- [Document Object](#document-object)
- [Node Object](#node-object)
- [Utility Functions](#utility-functions)
- [Data Types](#data-types)

---

## Package Commands

### `gumbo::parse`

Parse an HTML string and return a document object.

**Syntax:**
```tcl
gumbo::parse html_string
```

**Parameters:**
- `html_string` - String containing HTML to parse

**Returns:**
- Document object command name

**Example:**
```tcl
set doc [gumbo::parse "<html><body>Hello</body></html>"]
```

---

### `gumbo::parseFile`

Parse an HTML file and return a document object.

**Syntax:**
```tcl
gumbo::parseFile filename
```

**Parameters:**
- `filename` - Path to HTML file

**Returns:**
- Document object command name

**Errors:**
- Throws error if file cannot be opened

**Example:**
```tcl
set doc [gumbo::parseFile "index.html"]
```

---

## Document Object

Document objects are created by `gumbo::parse` or `gumbo::parseFile`. They represent the entire HTML document.

### `$doc documentElement`

Get the root element of the document (usually `<html>`).

**Syntax:**
```tcl
$doc documentElement
```

**Returns:**
- Node object for the root element

**Example:**
```tcl
set root [$doc documentElement]
```

---

### `$doc getElementById`

Find an element by its ID attribute.

**Syntax:**
```tcl
$doc getElementById id
```

**Parameters:**
- `id` - The ID to search for

**Returns:**
- Node object if found, empty string otherwise

**Example:**
```tcl
set header [$doc getElementById "header"]
if {$header ne ""} {
    puts [$header textContent]
}
```

---

### `$doc getElementsByTagName`

Find all elements with a given tag name.

**Syntax:**
```tcl
$doc getElementsByTagName tagname
```

**Parameters:**
- `tagname` - Tag name to search for (case-insensitive)

**Returns:**
- List of node objects

**Example:**
```tcl
set paragraphs [$doc getElementsByTagName p]
foreach p $paragraphs {
    puts [$p textContent]
}
```

---

### `$doc delete`

Delete the document and free all associated memory.

**Syntax:**
```tcl
$doc delete
```

**Important:** Always call this when done with a document. After calling delete, the document object and all node objects derived from it become invalid.

**Example:**
```tcl
set doc [gumbo::parse $html]
# ... use document ...
$doc delete
```

---

## Node Object

Node objects represent elements, text nodes, comments, etc. in the HTML document.

### `$node nodeName`

Get the name of the node.

**Syntax:**
```tcl
$node nodeName
```

**Returns:**
- For elements: tag name (lowercase)
- For text nodes: "#text"
- For comments: "#comment"

**Example:**
```tcl
set tag [$node nodeName]  ;# Returns "div", "p", etc.
```

---

### `$node nodeType`

Get the type of the node.

**Syntax:**
```tcl
$node nodeType
```

**Returns:**
- One of: "element", "text", "comment", "whitespace", "document"

**Example:**
```tcl
if {[$node nodeType] eq "element"} {
    puts "This is an element node"
}
```

---

### `$node getAttribute`

Get the value of an attribute.

**Syntax:**
```tcl
$node getAttribute attrname
```

**Parameters:**
- `attrname` - Name of the attribute

**Returns:**
- Attribute value as string, or empty string if attribute doesn't exist

**Example:**
```tcl
set href [$link getAttribute href]
set class [$div getAttribute class]
```

---

### `$node hasAttribute`

Check if an attribute exists.

**Syntax:**
```tcl
$node hasAttribute attrname
```

**Parameters:**
- `attrname` - Name of the attribute

**Returns:**
- 1 if attribute exists, 0 otherwise

**Example:**
```tcl
if {[$node hasAttribute id]} {
    puts "Node has an ID: [$node getAttribute id]"
}
```

---

### `$node attributes`

Get all attributes as a dictionary.

**Syntax:**
```tcl
$node attributes
```

**Returns:**
- Dictionary mapping attribute names to values

**Example:**
```tcl
set attrs [$node attributes]
dict for {name value} $attrs {
    puts "$name = $value"
}
```

---

### `$node textContent`

Get all text content from the node and its descendants.

**Syntax:**
```tcl
$node textContent
```

**Returns:**
- String containing all text

**Example:**
```tcl
set text [$paragraph textContent]
```

---

### `$node innerHTML`

Get the HTML content inside the node (children only).

**Syntax:**
```tcl
$node innerHTML
```

**Returns:**
- String containing inner HTML

**Example:**
```tcl
set inner [$div innerHTML]
# For <div><p>Hello</p></div>, returns "<p>Hello</p>"
```

---

### `$node outerHTML`

Get the HTML including the node itself.

**Syntax:**
```tcl
$node outerHTML
```

**Returns:**
- String containing outer HTML

**Example:**
```tcl
set outer [$div outerHTML]
# For <div><p>Hello</p></div>, returns "<div><p>Hello</p></div>"
```

---

### `$node childNodes`

Get all child nodes.

**Syntax:**
```tcl
$node childNodes
```

**Returns:**
- List of node objects

**Example:**
```tcl
set children [$node childNodes]
foreach child $children {
    puts [$child nodeName]
}
```

---

### `$node firstChild`

Get the first child node.

**Syntax:**
```tcl
$node firstChild
```

**Returns:**
- Node object or empty string if no children

**Example:**
```tcl
set first [$node firstChild]
if {$first ne ""} {
    puts [$first nodeName]
}
```

---

### `$node lastChild`

Get the last child node.

**Syntax:**
```tcl
$node lastChild
```

**Returns:**
- Node object or empty string if no children

**Example:**
```tcl
set last [$node lastChild]
```

---

### `$node parentNode`

Get the parent node.

**Syntax:**
```tcl
$node parentNode
```

**Returns:**
- Node object or empty string if no parent

**Example:**
```tcl
set parent [$node parentNode]
if {$parent ne ""} {
    puts "Parent: [$parent nodeName]"
}
```

---

### `$node nextSibling`

Get the next sibling node.

**Syntax:**
```tcl
$node nextSibling
```

**Returns:**
- Node object or empty string if no next sibling

**Example:**
```tcl
set next [$node nextSibling]
```

---

### `$node previousSibling`

Get the previous sibling node.

**Syntax:**
```tcl
$node previousSibling
```

**Returns:**
- Node object or empty string if no previous sibling

**Example:**
```tcl
set prev [$node previousSibling]
```

---

### `$node getElementsByTagName`

Find all descendant elements with a given tag name.

**Syntax:**
```tcl
$node getElementsByTagName tagname
```

**Parameters:**
- `tagname` - Tag name to search for

**Returns:**
- List of node objects

**Example:**
```tcl
set links [$div getElementsByTagName a]
```

---

### `$node getElementsByClassName`

Find all descendant elements with a given class name.

**Syntax:**
```tcl
$node getElementsByClassName classname
```

**Parameters:**
- `classname` - Class name to search for

**Returns:**
- List of node objects

**Note:** This does a simple substring match on the class attribute.

**Example:**
```tcl
set boxes [$container getElementsByClassName "box"]
```

---

### `$node delete`

Delete the node command (not the node itself).

**Syntax:**
```tcl
$node delete
```

**Note:** Usually not needed as nodes are automatically cleaned up when the document is deleted.

---

## Utility Functions

These functions are available when you source `gumbo.tcl`.

### `gumbo::parseUrl`

Parse HTML from a URL.

**Syntax:**
```tcl
gumbo::parseUrl url
```

**Parameters:**
- `url` - URL to fetch and parse

**Returns:**
- Document object

**Requires:** `package require http`

**Example:**
```tcl
source gumbo.tcl
set doc [gumbo::parseUrl "http://example.com"]
```

---

### `gumbo::querySelector`

Find first element matching a simple CSS selector.

**Syntax:**
```tcl
gumbo::querySelector node selector
```

**Parameters:**
- `node` - Node to search within
- `selector` - CSS selector (supports: tag, #id, .class)

**Returns:**
- Node object or empty string

**Example:**
```tcl
set elem [gumbo::querySelector $root "#header"]
set elem [gumbo::querySelector $root ".highlight"]
set elem [gumbo::querySelector $root "div"]
```

---

### `gumbo::querySelectorAll`

Find all elements matching a simple CSS selector.

**Syntax:**
```tcl
gumbo::querySelectorAll node selector
```

**Parameters:**
- `node` - Node to search within
- `selector` - CSS selector

**Returns:**
- List of node objects

**Example:**
```tcl
set boxes [gumbo::querySelectorAll $root ".box"]
```

---

### `gumbo::toDict`

Convert a node to a dictionary representation.

**Syntax:**
```tcl
gumbo::toDict node
```

**Returns:**
- Dictionary with keys: type, tag, attributes, children

**Example:**
```tcl
set dict [gumbo::toDict $node]
puts [dict get $dict tag]
```

---

### `gumbo::toList`

Convert a node to a list representation.

**Syntax:**
```tcl
gumbo::toList node
```

**Returns:**
- Nested list structure

**Example:**
```tcl
set list [gumbo::toList $node]
```

---

### `gumbo::extractText`

Extract and clean text from a node.

**Syntax:**
```tcl
gumbo::extractText node ?separator?
```

**Parameters:**
- `node` - Node to extract text from
- `separator` - Optional separator (default: " ")

**Returns:**
- Cleaned text string

**Example:**
```tcl
set text [gumbo::extractText $node]
```

---

### `gumbo::extractLinks`

Extract all links from a node.

**Syntax:**
```tcl
gumbo::extractLinks node
```

**Returns:**
- List of dictionaries with keys: href, text

**Example:**
```tcl
set links [gumbo::extractLinks $root]
foreach link $links {
    puts "[dict get $link text] -> [dict get $link href]"
}
```

---

### `gumbo::extractImages`

Extract all images from a node.

**Syntax:**
```tcl
gumbo::extractImages node
```

**Returns:**
- List of dictionaries with keys: src, alt

**Example:**
```tcl
set images [gumbo::extractImages $root]
foreach img $images {
    puts "[dict get $img alt] -> [dict get $img src]"
}
```

---

### `gumbo::extractMetadata`

Extract metadata from a document.

**Syntax:**
```tcl
gumbo::extractMetadata doc
```

**Returns:**
- Dictionary with keys: title, meta

**Example:**
```tcl
set metadata [gumbo::extractMetadata $doc]
puts "Title: [dict get $metadata title]"
```

---

### `gumbo::printStructure`

Print the structure of a node tree (for debugging).

**Syntax:**
```tcl
gumbo::printStructure node ?indent?
```

**Parameters:**
- `node` - Node to print
- `indent` - Starting indent level (default: 0)

**Example:**
```tcl
gumbo::printStructure $root
```

---

### `gumbo::walk`

Walk the DOM tree with a callback.

**Syntax:**
```tcl
gumbo::walk node callback
```

**Parameters:**
- `node` - Starting node
- `callback` - Command to call for each node

**Example:**
```tcl
gumbo::walk $root {apply {{node} {
    if {[$node nodeType] eq "element"} {
        puts [$node nodeName]
    }
}}}
```

---

### `gumbo::findAll`

Find all nodes matching a predicate.

**Syntax:**
```tcl
gumbo::findAll node predicate
```

**Parameters:**
- `node` - Starting node
- `predicate` - Command that returns true/false

**Returns:**
- List of matching nodes

**Example:**
```tcl
set results [gumbo::findAll $root {apply {{node} {
    expr {[$node nodeType] eq "element" && 
          [$node hasAttribute "data-id"]}
}}}]
```

---

## Data Types

### Node Types

- **element** - HTML element (div, p, a, etc.)
- **text** - Text content
- **comment** - HTML comment
- **whitespace** - Whitespace-only text
- **document** - Document root

### Tag Names

Tag names are always returned in lowercase (e.g., "div", "html", "body").

### Attribute Names

Attribute names are case-insensitive when querying but returned as-is from the HTML.

---

## Error Handling

Most operations return empty strings or empty lists when elements are not found. Wrap parsing operations in error handling:

```tcl
if {[catch {
    set doc [gumbo::parse $html]
    # ... process ...
    $doc delete
} err]} {
    puts "Error: $err"
}
```

---

## Memory Management

- Always call `$doc delete` when done with a document
- Node objects are automatically cleaned up when the document is deleted
- Don't use node objects after deleting their document

---

## Thread Safety

TclGumbo is not thread-safe. Each thread should have its own document objects.

---

## Performance Tips

1. Cache frequently accessed nodes
2. Use specific queries (getElementById) instead of broad searches
3. Delete documents when done to free memory
4. For large documents, process incrementally

---

## Version Information

- **Package Name:** TclGumbo
- **Version:** 1.0
- **Based on:** Google Gumbo Parser
- **TCL Version Required:** 8.5 or later
