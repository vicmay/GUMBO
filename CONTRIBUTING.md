# Contributing to TclGumbo

Thank you for your interest in contributing to TclGumbo! This document provides guidelines for contributing to the project.

## Getting Started

1. Fork the repository
2. Clone your fork
3. Create a feature branch
4. Make your changes
5. Test your changes
6. Submit a pull request

## Development Setup

### Prerequisites

- C compiler (gcc or clang)
- TCL 8.5 or later with development headers
- Google Gumbo parser library
- Make

### Building

```bash
make clean
make
```

### Testing

```bash
make test
```

## Code Style

### C Code

- Use 4 spaces for indentation (no tabs)
- Follow existing code style
- Add comments for complex logic
- Use descriptive variable names
- Keep functions focused and small

### TCL Code

- Use 4 spaces for indentation
- Follow TCL naming conventions
- Add documentation comments
- Use meaningful variable names

## Adding Features

### New C Functions

1. Add function prototype to `tclgumbo.h`
2. Implement function in `tclgumbo.c`
3. Add tests in `test.tcl`
4. Update documentation

### New TCL Utilities

1. Add function to `gumbo.tcl`
2. Export if needed
3. Add examples
4. Update documentation

## Testing

### Writing Tests

Add tests to `test.tcl`:

```tcl
puts "\nTest N: Description"
set html {<html>...</html>}
set doc [gumbo::parse $html]
# ... test code ...
test "Test description" {expression} expected_value
$doc delete
```

### Running Tests

```bash
make test
```

All tests should pass before submitting a pull request.

## Documentation

### Update Documentation

When adding features, update:

- `README.md` - Overview and features
- `API.md` - API reference
- `USAGE.md` - Usage examples
- `QUICKSTART.md` - If relevant to quick start

### Documentation Style

- Use clear, concise language
- Provide code examples
- Include expected output
- Document edge cases

## Examples

Add examples to `examples/` directory:

- Use descriptive filenames
- Add comments explaining the code
- Make scripts executable
- Test examples before submitting

## Pull Request Process

1. **Create a feature branch**
   ```bash
   git checkout -b feature/my-feature
   ```

2. **Make your changes**
   - Write clean, documented code
   - Add tests
   - Update documentation

3. **Test thoroughly**
   ```bash
   make clean
   make
   make test
   ```

4. **Commit with clear messages**
   ```bash
   git commit -m "Add feature: description"
   ```

5. **Push to your fork**
   ```bash
   git push origin feature/my-feature
   ```

6. **Submit pull request**
   - Describe your changes
   - Reference any related issues
   - Explain why the change is needed

## Code Review

- Be open to feedback
- Respond to comments promptly
- Make requested changes
- Keep discussions professional

## Bug Reports

### Reporting Bugs

Include:

- TclGumbo version
- TCL version
- Operating system
- Minimal reproducible example
- Expected vs actual behavior
- Error messages

### Bug Report Template

```markdown
**Version Information:**
- TclGumbo: 1.0
- TCL: 8.6
- OS: Ubuntu 22.04

**Description:**
Brief description of the bug

**Reproduction:**
```tcl
# Minimal code to reproduce
```

**Expected Behavior:**
What should happen

**Actual Behavior:**
What actually happens

**Error Messages:**
Any error messages
```

## Feature Requests

### Requesting Features

- Check if feature already exists
- Explain the use case
- Provide examples
- Discuss implementation approach

## Community

- Be respectful and inclusive
- Help others learn
- Share knowledge
- Give constructive feedback

## License

By contributing, you agree that your contributions will be licensed under the Apache 2.0 License.

## Questions?

- Open an issue for questions
- Check existing documentation
- Review examples

Thank you for contributing to TclGumbo!
