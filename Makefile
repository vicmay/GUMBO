# Makefile for TclGumbo package

# Package information
PACKAGE_NAME = Tclgumbo
PACKAGE_VERSION = 1.0

# Detect OS
UNAME_S := $(shell uname -s)

# Compiler and flags
CC = gcc
CFLAGS = -Wall -fPIC -O2
LDFLAGS = -shared

# TCL configuration
TCL_VERSION = 8.6
ifeq ($(UNAME_S),Darwin)
    # macOS
    TCL_INCLUDE = -I/usr/local/include -I/opt/homebrew/include
    TCL_LIB = -L/usr/local/lib -L/opt/homebrew/lib -ltcl$(TCL_VERSION)
    GUMBO_INCLUDE = -I/usr/local/include -I/opt/homebrew/include
    GUMBO_LIB = -L/usr/local/lib -L/opt/homebrew/lib -lgumbo
    SHLIB_EXT = .dylib
    LDFLAGS += -dynamiclib
else
    # Linux
    TCL_INCLUDE = -I/usr/include/tcl$(TCL_VERSION)
    TCL_LIB = -ltcl$(TCL_VERSION)
    GUMBO_INCLUDE = -I/usr/include
    GUMBO_LIB = -lgumbo
    SHLIB_EXT = .so
endif

# Installation directories
PREFIX = /usr/share/tcltk
INSTALL_DIR = $(PREFIX)/$(PACKAGE_NAME)$(PACKAGE_VERSION)

# Source files
SOURCES = tclgumbo.c
OBJECTS = $(SOURCES:.c=.o)
TARGET = libtclgumbo$(SHLIB_EXT)

# Default target
all: $(TARGET)

# Generate embedded TCL header
gumbo_tcl.h: gumbo.tcl make_tcl_header.tcl
	tclsh make_tcl_header.tcl

# Build shared library
$(TARGET): $(OBJECTS)
	$(CC) $(LDFLAGS) -o $@ $^ $(TCL_LIB) $(GUMBO_LIB)

# Compile object files
%.o: %.c tclgumbo.h gumbo_tcl.h
	$(CC) $(CFLAGS) $(TCL_INCLUDE) $(GUMBO_INCLUDE) -c $< -o $@

# Install
install: $(TARGET)
	mkdir -p $(INSTALL_DIR)
	cp $(TARGET) $(INSTALL_DIR)/
	cp pkgIndex.tcl $(INSTALL_DIR)/
	@echo "TclGumbo installed to $(INSTALL_DIR)"
	@echo "To use, add $(PREFIX) to your TCL auto_path"
	@echo "Note: TCL utilities are embedded in the library"

# Uninstall
uninstall:
	rm -rf $(INSTALL_DIR)
	@echo "TclGumbo uninstalled"

# Clean
clean:
	rm -f $(OBJECTS) $(TARGET)
	rm -f gumbo_tcl.h
	rm -f *~

# Test
test: $(TARGET)
	tclsh test.tcl

# Help
help:
	@echo "TclGumbo Makefile"
	@echo ""
	@echo "Targets:"
	@echo "  all       - Build the package (default)"
	@echo "  install   - Install the package"
	@echo "  uninstall - Uninstall the package"
	@echo "  clean     - Remove build artifacts"
	@echo "  test      - Run tests"
	@echo "  help      - Show this help message"
	@echo ""
	@echo "Variables:"
	@echo "  PREFIX    - Installation prefix (default: /usr/local)"
	@echo "  TCL_VERSION - TCL version (default: 8.6)"

.PHONY: all install uninstall clean test help
