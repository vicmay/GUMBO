/*
 * tclgumbo.h - Header file for TclGumbo package
 * 
 * TCL binding for Google's Gumbo HTML5 parser
 */

#ifndef TCLGUMBO_H
#define TCLGUMBO_H

#include <tcl.h>
#include <gumbo.h>

/* Version information */
#define TCLGUMBO_VERSION "1.0"
#define TCLGUMBO_PATCHLEVEL "1.0.0"

/* Object types */
typedef struct {
    GumboOutput* output;
    int refcount;
    char* baseUrl;  /* Base URL for resolving relative links (optional) */
} TclGumboDoc;

typedef struct {
    TclGumboDoc* doc;
    GumboNode* node;
} TclGumboNode;

/* Command structure */
typedef struct {
    Tcl_Interp* interp;
    Tcl_Command cmd;
    TclGumboDoc* doc;
    GumboNode* node;
} TclGumboNodeCmd;

/* Function prototypes */
int Tclgumbo_Init(Tcl_Interp *interp);
int Tclgumbo_SafeInit(Tcl_Interp *interp);

/* Parser functions */
int Gumbo_ParseCmd(ClientData clientData, Tcl_Interp *interp, 
                   int objc, Tcl_Obj *const objv[]);
int Gumbo_ParseFileCmd(ClientData clientData, Tcl_Interp *interp,
                       int objc, Tcl_Obj *const objv[]);
int Gumbo_ParseUrlCmd(ClientData clientData, Tcl_Interp *interp,
                      int objc, Tcl_Obj *const objv[]);

/* Document object commands */
int GumboDoc_Cmd(ClientData clientData, Tcl_Interp *interp,
                 int objc, Tcl_Obj *const objv[]);
void GumboDoc_Delete(ClientData clientData);

/* Node object commands */
int GumboNode_Cmd(ClientData clientData, Tcl_Interp *interp,
                  int objc, Tcl_Obj *const objv[]);
void GumboNode_Delete(ClientData clientData);

/* Helper functions */
Tcl_Obj* GumboNode_ToTclObj(Tcl_Interp* interp, TclGumboDoc* doc, GumboNode* node);
void GumboNode_GetText(GumboNode* node, Tcl_DString* ds);
void GumboNode_GetHTML(GumboNode* node, Tcl_DString* ds, int outer);
GumboNode* GumboNode_FindById(GumboNode* node, const char* id);
void GumboNode_FindByTagName(GumboNode* node, const char* tagname, Tcl_Obj* list);
void GumboNode_FindByClassName(GumboNode* node, const char* classname, Tcl_Obj* list);
const char* GumboNode_GetAttribute(GumboNode* node, const char* attrname);
int GumboNode_HasAttribute(GumboNode* node, const char* attrname);

#endif /* TCLGUMBO_H */
