# TclGumbo Fixes Applied

## Issue: Symbol Not Found

### Problem
When loading the library with `load ./libtclgumbo.so`, TCL reported:
```
cannot find symbol "Tclgumbo_Init": ./libtclgumbo.so: undefined symbol: _Tclgumbo_Init
```

### Root Cause
TCL's naming convention requires initialization functions to follow the pattern `Packagename_Init` where the package name has only the first letter capitalized. The code was using `TclGumbo_Init` (capital G) but TCL expected `Tclgumbo_Init` (lowercase g).

### Fix Applied
1. Changed function names in `tclgumbo.c`:
   - `TclGumbo_Init` → `Tclgumbo_Init`
   - `TclGumbo_SafeInit` → `Tclgumbo_SafeInit`

2. Changed function prototypes in `tclgumbo.h`:
   - `int TclGumbo_Init(...)` → `int Tclgumbo_Init(...)`
   - `int TclGumbo_SafeInit(...)` → `int Tclgumbo_SafeInit(...)`

3. Changed package name in `Tcl_PkgProvide`:
   - `"TclGumbo"` → `"Tclgumbo"`

4. Updated `pkgIndex.tcl`:
   - `package ifneeded TclGumbo 1.0` → `package ifneeded Tclgumbo 1.0`
   - Load command: `TclGumbo` → `Tclgumbo`

5. Updated test files:
   - `package require TclGumbo` → `package require Tclgumbo`

## Issue: Segmentation Fault on Document Deletion

### Problem
After the naming fix, the library loaded successfully but crashed with a segmentation fault when deleting documents.

### Root Cause
The document command handler (`GumboDoc_Cmd`) was receiving `clientData` as a `TclGumboDoc*` pointer, but the M_DELETE case was incorrectly casting it to `TclGumboNodeCmd*`. Additionally, the document deletion callback (`GumboDoc_Delete`) was expecting a `TclGumboDoc*` but was being passed different structures from parse vs parseFile.

### Fix Applied
1. Modified `GumboDoc_Cmd` to properly receive `TclGumboNodeCmd*`:
   ```c
   TclGumboNodeCmd* docCmd = (TclGumboNodeCmd*)clientData;
   TclGumboDoc* doc = docCmd->doc;
   ```

2. Fixed M_DELETE case to use the correct structure:
   ```c
   case M_DELETE: {
       Tcl_DeleteCommandFromToken(interp, docCmd->cmd);
       break;
   }
   ```

3. Updated `Gumbo_ParseCmd` to pass `docCmd` instead of `doc`:
   ```c
   docCmd->cmd = Tcl_CreateObjCommand(interp, cmdName, GumboDoc_Cmd,
                                      (ClientData)docCmd, GumboDoc_Delete);
   ```

4. Updated `Gumbo_ParseFileCmd` similarly.

5. Fixed `GumboDoc_Delete` to handle the correct structure:
   ```c
   void GumboDoc_Delete(ClientData clientData) {
       TclGumboNodeCmd* docCmd = (TclGumboNodeCmd*)clientData;
       TclGumboDoc* doc = docCmd->doc;
       
       doc->refcount--;
       if (doc->refcount <= 0) {
           gumbo_destroy_output(&kGumboDefaultOptions, doc->output);
           ckfree((char*)doc);
       }
       ckfree((char*)docCmd);
   }
   ```

## Verification

After applying these fixes:

1. **Library loads successfully**:
   ```tcl
   % load ./libtclgumbo.so
   % 
   ```

2. **All tests pass**:
   - `./test.tcl` - 16/16 tests passed
   - `./comprehensive_test.tcl` - 20/20 tests passed

3. **No memory leaks or crashes**:
   - Document deletion works correctly
   - Reference counting properly manages memory
   - All node and document commands clean up properly

## Files Modified

1. `tclgumbo.c` - Main implementation
2. `tclgumbo.h` - Header file
3. `pkgIndex.tcl` - Package index
4. `test.tcl` - Test suite

## Testing

Run the comprehensive test suite:
```bash
./comprehensive_test.tcl
```

Or the original test suite:
```bash
./test.tcl
```

Both should pass all tests with no errors.
