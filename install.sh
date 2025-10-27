#!/bin/bash
#
# Installation script for TclGumbo
#

set -e

echo "TclGumbo Installation Script"
echo "============================"
echo ""

# Check for required tools
check_command() {
    if ! command -v $1 &> /dev/null; then
        echo "Error: $1 is not installed"
        return 1
    fi
    return 0
}

echo "Checking prerequisites..."

if ! check_command gcc && ! check_command clang; then
    echo "Error: No C compiler found. Please install gcc or clang."
    exit 1
fi

if ! check_command tclsh; then
    echo "Error: TCL is not installed. Please install TCL 8.5 or later."
    exit 1
fi

echo "✓ C compiler found"
echo "✓ TCL found"

# Check for Gumbo library
echo ""
echo "Checking for Gumbo library..."

if [ -f /usr/include/gumbo.h ] || [ -f /usr/local/include/gumbo.h ] || [ -f /opt/homebrew/include/gumbo.h ]; then
    echo "✓ Gumbo library found"
else
    echo "Warning: Gumbo library not found in standard locations"
    echo ""
    echo "Please install Gumbo first:"
    echo ""
    echo "  Ubuntu/Debian:"
    echo "    sudo apt-get install libgumbo-dev"
    echo ""
    echo "  macOS (Homebrew):"
    echo "    brew install gumbo-parser"
    echo ""
    echo "  From source:"
    echo "    git clone https://github.com/google/gumbo-parser.git"
    echo "    cd gumbo-parser"
    echo "    ./autogen.sh"
    echo "    ./configure"
    echo "    make"
    echo "    sudo make install"
    echo ""
    read -p "Continue anyway? (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Build
echo ""
echo "Building TclGumbo..."
make clean
make

if [ $? -ne 0 ]; then
    echo "Error: Build failed"
    exit 1
fi

echo "✓ Build successful"

# Install
echo ""
echo "Installing TclGumbo..."
echo "(This may require sudo privileges)"

sudo make install

if [ $? -ne 0 ]; then
    echo "Error: Installation failed"
    exit 1
fi

echo "✓ Installation successful"

# Test
echo ""
echo "Running tests..."
make test

if [ $? -eq 0 ]; then
    echo "✓ All tests passed"
else
    echo "Warning: Some tests failed"
fi

echo ""
echo "Installation complete!"
echo ""
echo "To use TclGumbo in your scripts:"
echo "  package require TclGumbo"
echo ""
echo "See examples/ directory for usage examples"
echo "See README.md for full documentation"
