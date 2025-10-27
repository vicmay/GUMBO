/*
 * tclgumbo.c - Main implementation file for TclGumbo package
 * 
 * TCL binding for Google's Gumbo HTML5 parser
 */

#include "tclgumbo.h"
#include <string.h>
#include <stdlib.h>
#include <stdio.h>

/* Counter for generating unique command names */
static int nodeCounter = 0;
static int docCounter = 0;

/*
 * Helper function to get tag name as string
 */
static const char* GumboTag_ToString(GumboTag tag) {
    return gumbo_normalized_tagname(tag);
}

/*
 * Helper function to check if node has an attribute
 */
int GumboNode_HasAttribute(GumboNode* node, const char* attrname) {
    if (node->type != GUMBO_NODE_ELEMENT) {
        return 0;
    }
    
    GumboAttribute* attr = gumbo_get_attribute(&node->v.element.attributes, attrname);
    return (attr != NULL);
}

/*
 * Helper function to get attribute value
 */
const char* GumboNode_GetAttribute(GumboNode* node, const char* attrname) {
    if (node->type != GUMBO_NODE_ELEMENT) {
        return NULL;
    }
    
    GumboAttribute* attr = gumbo_get_attribute(&node->v.element.attributes, attrname);
    if (attr) {
        return attr->value;
    }
    return NULL;
}

/*
 * Recursively extract text content from a node
 */
void GumboNode_GetText(GumboNode* node, Tcl_DString* ds) {
    if (node->type == GUMBO_NODE_TEXT || node->type == GUMBO_NODE_WHITESPACE) {
        Tcl_DStringAppend(ds, node->v.text.text, -1);
    } else if (node->type == GUMBO_NODE_ELEMENT) {
        GumboVector* children = &node->v.element.children;
        for (unsigned int i = 0; i < children->length; i++) {
            GumboNode_GetText((GumboNode*)children->data[i], ds);
        }
    }
}

/*
 * Generate HTML string from node
 */
void GumboNode_GetHTML(GumboNode* node, Tcl_DString* ds, int outer) {
    if (node->type == GUMBO_NODE_TEXT || node->type == GUMBO_NODE_WHITESPACE) {
        Tcl_DStringAppend(ds, node->v.text.text, -1);
    } else if (node->type == GUMBO_NODE_ELEMENT) {
        if (outer) {
            Tcl_DStringAppend(ds, "<", 1);
            Tcl_DStringAppend(ds, GumboTag_ToString(node->v.element.tag), -1);
            
            /* Add attributes */
            GumboVector* attrs = &node->v.element.attributes;
            for (unsigned int i = 0; i < attrs->length; i++) {
                GumboAttribute* attr = (GumboAttribute*)attrs->data[i];
                Tcl_DStringAppend(ds, " ", 1);
                Tcl_DStringAppend(ds, attr->name, -1);
                Tcl_DStringAppend(ds, "=\"", 2);
                Tcl_DStringAppend(ds, attr->value, -1);
                Tcl_DStringAppend(ds, "\"", 1);
            }
            Tcl_DStringAppend(ds, ">", 1);
        }
        
        /* Add children */
        GumboVector* children = &node->v.element.children;
        for (unsigned int i = 0; i < children->length; i++) {
            GumboNode_GetHTML((GumboNode*)children->data[i], ds, 1);
        }
        
        if (outer) {
            Tcl_DStringAppend(ds, "</", 2);
            Tcl_DStringAppend(ds, GumboTag_ToString(node->v.element.tag), -1);
            Tcl_DStringAppend(ds, ">", 1);
        }
    } else if (node->type == GUMBO_NODE_COMMENT) {
        Tcl_DStringAppend(ds, "<!--", 4);
        Tcl_DStringAppend(ds, node->v.text.text, -1);
        Tcl_DStringAppend(ds, "-->", 3);
    }
}

/*
 * Find node by ID (recursive search)
 */
GumboNode* GumboNode_FindById(GumboNode* node, const char* id) {
    if (node->type == GUMBO_NODE_ELEMENT) {
        const char* node_id = GumboNode_GetAttribute(node, "id");
        if (node_id && strcmp(node_id, id) == 0) {
            return node;
        }
        
        GumboVector* children = &node->v.element.children;
        for (unsigned int i = 0; i < children->length; i++) {
            GumboNode* result = GumboNode_FindById((GumboNode*)children->data[i], id);
            if (result) {
                return result;
            }
        }
    }
    return NULL;
}

/*
 * Find all nodes with given tag name (recursive)
 */
void GumboNode_FindByTagName(GumboNode* node, const char* tagname, Tcl_Obj* list) {
    if (node->type == GUMBO_NODE_ELEMENT) {
        const char* node_tag = GumboTag_ToString(node->v.element.tag);
        if (strcmp(node_tag, tagname) == 0) {
            /* We'll add the node pointer as a long - will be wrapped later */
            Tcl_ListObjAppendElement(NULL, list, Tcl_NewLongObj((long)node));
        }
        
        GumboVector* children = &node->v.element.children;
        for (unsigned int i = 0; i < children->length; i++) {
            GumboNode_FindByTagName((GumboNode*)children->data[i], tagname, list);
        }
    }
}

/*
 * Find all nodes with given class name (recursive)
 */
void GumboNode_FindByClassName(GumboNode* node, const char* classname, Tcl_Obj* list) {
    if (node->type == GUMBO_NODE_ELEMENT) {
        const char* class_attr = GumboNode_GetAttribute(node, "class");
        if (class_attr) {
            /* Simple class matching - could be improved */
            if (strstr(class_attr, classname) != NULL) {
                Tcl_ListObjAppendElement(NULL, list, Tcl_NewLongObj((long)node));
            }
        }
        
        GumboVector* children = &node->v.element.children;
        for (unsigned int i = 0; i < children->length; i++) {
            GumboNode_FindByClassName((GumboNode*)children->data[i], classname, list);
        }
    }
}

/*
 * Create a TCL command for a node
 */
Tcl_Obj* GumboNode_ToTclObj(Tcl_Interp* interp, TclGumboDoc* doc, GumboNode* node) {
    char cmdName[64];
    TclGumboNodeCmd* nodeCmd;
    
    if (node == NULL) {
        return Tcl_NewObj();
    }
    
    /* Create unique command name */
    snprintf(cmdName, sizeof(cmdName), "::gumbo::node%d", nodeCounter++);
    
    /* Allocate command data */
    nodeCmd = (TclGumboNodeCmd*)ckalloc(sizeof(TclGumboNodeCmd));
    nodeCmd->interp = interp;
    nodeCmd->doc = doc;
    nodeCmd->node = node;
    doc->refcount++;  /* Increment doc refcount */
    
    /* Create command */
    nodeCmd->cmd = Tcl_CreateObjCommand(interp, cmdName, GumboNode_Cmd,
                                        (ClientData)nodeCmd, GumboNode_Delete);
    
    return Tcl_NewStringObj(cmdName, -1);
}

/*
 * Node object command implementation
 */
int GumboNode_Cmd(ClientData clientData, Tcl_Interp *interp,
                  int objc, Tcl_Obj *const objv[]) {
    TclGumboNodeCmd* nodeCmd = (TclGumboNodeCmd*)clientData;
    GumboNode* node = nodeCmd->node;
    
    static const char *methods[] = {
        "nodeName", "nodeType", "getAttribute", "hasAttribute", "attributes",
        "textContent", "innerHTML", "outerHTML", "childNodes", "firstChild",
        "lastChild", "parentNode", "nextSibling", "previousSibling",
        "getElementsByTagName", "getElementsByClassName", "delete", NULL
    };
    enum methods {
        M_NODENAME, M_NODETYPE, M_GETATTR, M_HASATTR, M_ATTRS,
        M_TEXTCONTENT, M_INNERHTML, M_OUTERHTML, M_CHILDNODES, M_FIRSTCHILD,
        M_LASTCHILD, M_PARENTNODE, M_NEXTSIBLING, M_PREVSIBLING,
        M_GETBYTAGNAME, M_GETBYCLASSNAME, M_DELETE
    };
    int index;
    
    if (objc < 2) {
        Tcl_WrongNumArgs(interp, 1, objv, "method ?arg ...?");
        return TCL_ERROR;
    }
    
    if (Tcl_GetIndexFromObj(interp, objv[1], methods, "method", 0, &index) != TCL_OK) {
        return TCL_ERROR;
    }
    
    switch ((enum methods)index) {
        case M_NODENAME: {
            if (node->type == GUMBO_NODE_ELEMENT) {
                Tcl_SetObjResult(interp, Tcl_NewStringObj(
                    GumboTag_ToString(node->v.element.tag), -1));
            } else {
                Tcl_SetObjResult(interp, Tcl_NewStringObj("#text", -1));
            }
            break;
        }
        
        case M_NODETYPE: {
            const char* type;
            switch (node->type) {
                case GUMBO_NODE_ELEMENT: type = "element"; break;
                case GUMBO_NODE_TEXT: type = "text"; break;
                case GUMBO_NODE_COMMENT: type = "comment"; break;
                case GUMBO_NODE_WHITESPACE: type = "whitespace"; break;
                case GUMBO_NODE_DOCUMENT: type = "document"; break;
                default: type = "unknown"; break;
            }
            Tcl_SetObjResult(interp, Tcl_NewStringObj(type, -1));
            break;
        }
        
        case M_GETATTR: {
            if (objc != 3) {
                Tcl_WrongNumArgs(interp, 2, objv, "attrname");
                return TCL_ERROR;
            }
            const char* attrname = Tcl_GetString(objv[2]);
            const char* value = GumboNode_GetAttribute(node, attrname);
            if (value) {
                Tcl_SetObjResult(interp, Tcl_NewStringObj(value, -1));
            } else {
                Tcl_SetObjResult(interp, Tcl_NewStringObj("", 0));
            }
            break;
        }
        
        case M_HASATTR: {
            if (objc != 3) {
                Tcl_WrongNumArgs(interp, 2, objv, "attrname");
                return TCL_ERROR;
            }
            const char* attrname = Tcl_GetString(objv[2]);
            Tcl_SetObjResult(interp, Tcl_NewBooleanObj(
                GumboNode_HasAttribute(node, attrname)));
            break;
        }
        
        case M_ATTRS: {
            if (node->type == GUMBO_NODE_ELEMENT) {
                Tcl_Obj* dict = Tcl_NewDictObj();
                GumboVector* attrs = &node->v.element.attributes;
                for (unsigned int i = 0; i < attrs->length; i++) {
                    GumboAttribute* attr = (GumboAttribute*)attrs->data[i];
                    Tcl_DictObjPut(interp, dict,
                                   Tcl_NewStringObj(attr->name, -1),
                                   Tcl_NewStringObj(attr->value, -1));
                }
                Tcl_SetObjResult(interp, dict);
            } else {
                Tcl_SetObjResult(interp, Tcl_NewDictObj());
            }
            break;
        }
        
        case M_TEXTCONTENT: {
            Tcl_DString ds;
            Tcl_DStringInit(&ds);
            GumboNode_GetText(node, &ds);
            Tcl_SetObjResult(interp, Tcl_NewStringObj(
                Tcl_DStringValue(&ds), Tcl_DStringLength(&ds)));
            Tcl_DStringFree(&ds);
            break;
        }
        
        case M_INNERHTML: {
            Tcl_DString ds;
            Tcl_DStringInit(&ds);
            GumboNode_GetHTML(node, &ds, 0);
            Tcl_SetObjResult(interp, Tcl_NewStringObj(
                Tcl_DStringValue(&ds), Tcl_DStringLength(&ds)));
            Tcl_DStringFree(&ds);
            break;
        }
        
        case M_OUTERHTML: {
            Tcl_DString ds;
            Tcl_DStringInit(&ds);
            GumboNode_GetHTML(node, &ds, 1);
            Tcl_SetObjResult(interp, Tcl_NewStringObj(
                Tcl_DStringValue(&ds), Tcl_DStringLength(&ds)));
            Tcl_DStringFree(&ds);
            break;
        }
        
        case M_CHILDNODES: {
            Tcl_Obj* list = Tcl_NewListObj(0, NULL);
            if (node->type == GUMBO_NODE_ELEMENT) {
                GumboVector* children = &node->v.element.children;
                for (unsigned int i = 0; i < children->length; i++) {
                    GumboNode* child = (GumboNode*)children->data[i];
                    Tcl_ListObjAppendElement(interp, list,
                        GumboNode_ToTclObj(interp, nodeCmd->doc, child));
                }
            }
            Tcl_SetObjResult(interp, list);
            break;
        }
        
        case M_FIRSTCHILD: {
            if (node->type == GUMBO_NODE_ELEMENT) {
                GumboVector* children = &node->v.element.children;
                if (children->length > 0) {
                    GumboNode* child = (GumboNode*)children->data[0];
                    Tcl_SetObjResult(interp, GumboNode_ToTclObj(interp, nodeCmd->doc, child));
                }
            }
            break;
        }
        
        case M_LASTCHILD: {
            if (node->type == GUMBO_NODE_ELEMENT) {
                GumboVector* children = &node->v.element.children;
                if (children->length > 0) {
                    GumboNode* child = (GumboNode*)children->data[children->length - 1];
                    Tcl_SetObjResult(interp, GumboNode_ToTclObj(interp, nodeCmd->doc, child));
                }
            }
            break;
        }
        
        case M_PARENTNODE: {
            if (node->parent) {
                Tcl_SetObjResult(interp, GumboNode_ToTclObj(interp, nodeCmd->doc, node->parent));
            }
            break;
        }
        
        case M_NEXTSIBLING: {
            if (node->parent && node->parent->type == GUMBO_NODE_ELEMENT) {
                GumboVector* siblings = &node->parent->v.element.children;
                for (unsigned int i = 0; i < siblings->length - 1; i++) {
                    if (siblings->data[i] == node) {
                        GumboNode* next = (GumboNode*)siblings->data[i + 1];
                        Tcl_SetObjResult(interp, GumboNode_ToTclObj(interp, nodeCmd->doc, next));
                        break;
                    }
                }
            }
            break;
        }
        
        case M_PREVSIBLING: {
            if (node->parent && node->parent->type == GUMBO_NODE_ELEMENT) {
                GumboVector* siblings = &node->parent->v.element.children;
                for (unsigned int i = 1; i < siblings->length; i++) {
                    if (siblings->data[i] == node) {
                        GumboNode* prev = (GumboNode*)siblings->data[i - 1];
                        Tcl_SetObjResult(interp, GumboNode_ToTclObj(interp, nodeCmd->doc, prev));
                        break;
                    }
                }
            }
            break;
        }
        
        case M_GETBYTAGNAME: {
            if (objc != 3) {
                Tcl_WrongNumArgs(interp, 2, objv, "tagname");
                return TCL_ERROR;
            }
            const char* tagname = Tcl_GetString(objv[2]);
            Tcl_Obj* tempList = Tcl_NewListObj(0, NULL);
            GumboNode_FindByTagName(node, tagname, tempList);
            
            /* Convert node pointers to commands */
            Tcl_Obj* resultList = Tcl_NewListObj(0, NULL);
            int listLen;
            Tcl_ListObjLength(interp, tempList, &listLen);
            for (int i = 0; i < listLen; i++) {
                Tcl_Obj* elem;
                Tcl_ListObjIndex(interp, tempList, i, &elem);
                long nodePtr;
                Tcl_GetLongFromObj(interp, elem, &nodePtr);
                GumboNode* foundNode = (GumboNode*)nodePtr;
                Tcl_ListObjAppendElement(interp, resultList,
                    GumboNode_ToTclObj(interp, nodeCmd->doc, foundNode));
            }
            Tcl_DecrRefCount(tempList);
            Tcl_SetObjResult(interp, resultList);
            break;
        }
        
        case M_GETBYCLASSNAME: {
            if (objc != 3) {
                Tcl_WrongNumArgs(interp, 2, objv, "classname");
                return TCL_ERROR;
            }
            const char* classname = Tcl_GetString(objv[2]);
            Tcl_Obj* tempList = Tcl_NewListObj(0, NULL);
            GumboNode_FindByClassName(node, classname, tempList);
            
            /* Convert node pointers to commands */
            Tcl_Obj* resultList = Tcl_NewListObj(0, NULL);
            int listLen;
            Tcl_ListObjLength(interp, tempList, &listLen);
            for (int i = 0; i < listLen; i++) {
                Tcl_Obj* elem;
                Tcl_ListObjIndex(interp, tempList, i, &elem);
                long nodePtr;
                Tcl_GetLongFromObj(interp, elem, &nodePtr);
                GumboNode* foundNode = (GumboNode*)nodePtr;
                Tcl_ListObjAppendElement(interp, resultList,
                    GumboNode_ToTclObj(interp, nodeCmd->doc, foundNode));
            }
            Tcl_DecrRefCount(tempList);
            Tcl_SetObjResult(interp, resultList);
            break;
        }
        
        case M_DELETE: {
            Tcl_DeleteCommandFromToken(interp, nodeCmd->cmd);
            break;
        }
    }
    
    return TCL_OK;
}

/*
 * Node deletion callback
 */
void GumboNode_Delete(ClientData clientData) {
    TclGumboNodeCmd* nodeCmd = (TclGumboNodeCmd*)clientData;
    
    /* Decrement document refcount */
    nodeCmd->doc->refcount--;
    
    /* If refcount reaches 0, the document will be cleaned up by its own delete */
    
    ckfree((char*)nodeCmd);
}

/*
 * Document object command implementation
 */
int GumboDoc_Cmd(ClientData clientData, Tcl_Interp *interp,
                 int objc, Tcl_Obj *const objv[]) {
    TclGumboNodeCmd* docCmd = (TclGumboNodeCmd*)clientData;
    TclGumboDoc* doc = docCmd->doc;
    
    static const char *methods[] = {
        "documentElement", "getElementById", "getElementsByTagName", "baseUrl", "delete", NULL
    };
    enum methods {
        M_DOCELEMENT, M_GETBYID, M_GETBYTAGNAME, M_BASEURL, M_DELETE
    };
    int index;
    
    if (objc < 2) {
        Tcl_WrongNumArgs(interp, 1, objv, "method ?arg ...?");
        return TCL_ERROR;
    }
    
    if (Tcl_GetIndexFromObj(interp, objv[1], methods, "method", 0, &index) != TCL_OK) {
        return TCL_ERROR;
    }
    
    switch ((enum methods)index) {
        case M_DOCELEMENT: {
            if (doc->output->root) {
                Tcl_SetObjResult(interp, GumboNode_ToTclObj(interp, doc, doc->output->root));
            }
            break;
        }
        
        case M_GETBYID: {
            if (objc != 3) {
                Tcl_WrongNumArgs(interp, 2, objv, "id");
                return TCL_ERROR;
            }
            const char* id = Tcl_GetString(objv[2]);
            GumboNode* node = GumboNode_FindById(doc->output->root, id);
            if (node) {
                Tcl_SetObjResult(interp, GumboNode_ToTclObj(interp, doc, node));
            }
            break;
        }
        
        case M_GETBYTAGNAME: {
            if (objc != 3) {
                Tcl_WrongNumArgs(interp, 2, objv, "tagname");
                return TCL_ERROR;
            }
            const char* tagname = Tcl_GetString(objv[2]);
            Tcl_Obj* tempList = Tcl_NewListObj(0, NULL);
            GumboNode_FindByTagName(doc->output->root, tagname, tempList);
            
            /* Convert node pointers to commands */
            Tcl_Obj* resultList = Tcl_NewListObj(0, NULL);
            int listLen;
            Tcl_ListObjLength(interp, tempList, &listLen);
            for (int i = 0; i < listLen; i++) {
                Tcl_Obj* elem;
                Tcl_ListObjIndex(interp, tempList, i, &elem);
                long nodePtr;
                Tcl_GetLongFromObj(interp, elem, &nodePtr);
                GumboNode* foundNode = (GumboNode*)nodePtr;
                Tcl_ListObjAppendElement(interp, resultList,
                    GumboNode_ToTclObj(interp, doc, foundNode));
            }
            Tcl_DecrRefCount(tempList);
            Tcl_SetObjResult(interp, resultList);
            break;
        }
        
        case M_BASEURL: {
            if (doc->baseUrl) {
                Tcl_SetObjResult(interp, Tcl_NewStringObj(doc->baseUrl, -1));
            } else {
                Tcl_SetObjResult(interp, Tcl_NewStringObj("", -1));
            }
            break;
        }
        
        case M_DELETE: {
            Tcl_DeleteCommandFromToken(interp, docCmd->cmd);
            break;
        }
    }
    
    return TCL_OK;
}

/*
 * Document deletion callback
 */
void GumboDoc_Delete(ClientData clientData) {
    TclGumboNodeCmd* docCmd = (TclGumboNodeCmd*)clientData;
    TclGumboDoc* doc = docCmd->doc;
    
    /* Decrement document refcount */
    doc->refcount--;
    
    /* Only free if no nodes are referencing this document */
    if (doc->refcount <= 0) {
        gumbo_destroy_output(&kGumboDefaultOptions, doc->output);
        if (doc->baseUrl) {
            ckfree(doc->baseUrl);
        }
        ckfree((char*)doc);
    }
    
    /* Free the command structure */
    ckfree((char*)docCmd);
}

/*
 * gumbo::parse command - Parse HTML string
 */
int Gumbo_ParseCmd(ClientData clientData, Tcl_Interp *interp,
                   int objc, Tcl_Obj *const objv[]) {
    if (objc != 2) {
        Tcl_WrongNumArgs(interp, 1, objv, "html");
        return TCL_ERROR;
    }
    
    const char* html = Tcl_GetString(objv[1]);
    GumboOutput* output = gumbo_parse(html);
    
    if (!output) {
        Tcl_SetObjResult(interp, Tcl_NewStringObj("Failed to parse HTML", -1));
        return TCL_ERROR;
    }
    
    /* Create document object */
    TclGumboDoc* doc = (TclGumboDoc*)ckalloc(sizeof(TclGumboDoc));
    doc->output = output;
    doc->refcount = 1;
    doc->baseUrl = NULL;
    
    /* Create command */
    char cmdName[64];
    snprintf(cmdName, sizeof(cmdName), "::gumbo::doc%d", docCounter++);
    
    TclGumboNodeCmd* docCmd = (TclGumboNodeCmd*)ckalloc(sizeof(TclGumboNodeCmd));
    docCmd->interp = interp;
    docCmd->doc = doc;
    docCmd->node = output->document;
    docCmd->cmd = Tcl_CreateObjCommand(interp, cmdName, GumboDoc_Cmd,
                                       (ClientData)docCmd, GumboDoc_Delete);
    
    Tcl_SetObjResult(interp, Tcl_NewStringObj(cmdName, -1));
    return TCL_OK;
}

/*
 * gumbo::parseFile command - Parse HTML file
 */
int Gumbo_ParseFileCmd(ClientData clientData, Tcl_Interp *interp,
                       int objc, Tcl_Obj *const objv[]) {
    if (objc != 2) {
        Tcl_WrongNumArgs(interp, 1, objv, "filename");
        return TCL_ERROR;
    }
    
    const char* filename = Tcl_GetString(objv[1]);
    FILE* fp = fopen(filename, "r");
    if (!fp) {
        Tcl_SetObjResult(interp, Tcl_NewStringObj("Cannot open file", -1));
        return TCL_ERROR;
    }
    
    /* Read file contents */
    fseek(fp, 0, SEEK_END);
    long size = ftell(fp);
    fseek(fp, 0, SEEK_SET);
    
    char* html = (char*)ckalloc(size + 1);
    fread(html, 1, size, fp);
    html[size] = '\0';
    fclose(fp);
    
    /* Parse */
    GumboOutput* output = gumbo_parse(html);
    ckfree(html);
    
    if (!output) {
        Tcl_SetObjResult(interp, Tcl_NewStringObj("Failed to parse HTML", -1));
        return TCL_ERROR;
    }
    
    /* Create document object */
    TclGumboDoc* doc = (TclGumboDoc*)ckalloc(sizeof(TclGumboDoc));
    doc->output = output;
    doc->refcount = 1;
    doc->baseUrl = NULL;
    
    /* Create command */
    char cmdName[64];
    snprintf(cmdName, sizeof(cmdName), "::gumbo::doc%d", docCounter++);
    
    TclGumboNodeCmd* docCmd = (TclGumboNodeCmd*)ckalloc(sizeof(TclGumboNodeCmd));
    docCmd->interp = interp;
    docCmd->doc = doc;
    docCmd->node = output->document;
    docCmd->cmd = Tcl_CreateObjCommand(interp, cmdName, GumboDoc_Cmd,
                                       (ClientData)docCmd, GumboDoc_Delete);
    
    Tcl_SetObjResult(interp, Tcl_NewStringObj(cmdName, -1));
    return TCL_OK;
}

/*
 * gumbo::parseUrl command - Parse HTML from URL using http package
 */
int Gumbo_ParseUrlCmd(ClientData clientData, Tcl_Interp *interp,
                      int objc, Tcl_Obj *const objv[]) {
    if (objc != 2) {
        Tcl_WrongNumArgs(interp, 1, objv, "url");
        return TCL_ERROR;
    }
    
    const char* url = Tcl_GetString(objv[1]);
    
    /* Load http package if not already loaded */
    if (Tcl_Eval(interp, "package require http") != TCL_OK) {
        return TCL_ERROR;
    }
    
    /* Try to load TLS for HTTPS support (optional) */
    if (strncmp(url, "https://", 8) == 0) {
        /* Try to load tls package and register with http */
        if (Tcl_Eval(interp, "catch {package require tls; ::http::register https 443 ::tls::socket}") != TCL_OK) {
            /* Ignore error - will fail later with better message */
        }
    }
    
    /* Build the http::geturl command */
    Tcl_DString cmd;
    Tcl_DStringInit(&cmd);
    Tcl_DStringAppend(&cmd, "::http::geturl {", -1);
    Tcl_DStringAppend(&cmd, url, -1);
    Tcl_DStringAppend(&cmd, "}", -1);
    
    /* Execute http::geturl */
    if (Tcl_Eval(interp, Tcl_DStringValue(&cmd)) != TCL_OK) {
        Tcl_DStringFree(&cmd);
        return TCL_ERROR;
    }
    Tcl_DStringFree(&cmd);
    
    /* Get the token */
    const char* token = Tcl_GetStringResult(interp);
    
    /* Get the data from the token */
    Tcl_DStringInit(&cmd);
    Tcl_DStringAppend(&cmd, "::http::data ", -1);
    Tcl_DStringAppend(&cmd, token, -1);
    
    if (Tcl_Eval(interp, Tcl_DStringValue(&cmd)) != TCL_OK) {
        Tcl_DStringFree(&cmd);
        /* Clean up token */
        Tcl_DStringInit(&cmd);
        Tcl_DStringAppend(&cmd, "::http::cleanup ", -1);
        Tcl_DStringAppend(&cmd, token, -1);
        Tcl_Eval(interp, Tcl_DStringValue(&cmd));
        Tcl_DStringFree(&cmd);
        return TCL_ERROR;
    }
    
    /* Get the HTML content */
    const char* html = Tcl_GetStringResult(interp);
    
    /* Parse the HTML */
    GumboOutput* output = gumbo_parse(html);
    
    /* Save the URL for later (make a copy) */
    char* savedUrl = (char*)ckalloc(strlen(url) + 1);
    strcpy(savedUrl, url);
    
    /* Clean up the http token */
    Tcl_DStringFree(&cmd);
    Tcl_DStringInit(&cmd);
    Tcl_DStringAppend(&cmd, "::http::cleanup ", -1);
    Tcl_DStringAppend(&cmd, token, -1);
    Tcl_Eval(interp, Tcl_DStringValue(&cmd));
    Tcl_DStringFree(&cmd);
    
    if (!output) {
        Tcl_SetObjResult(interp, Tcl_NewStringObj("Failed to parse HTML", -1));
        return TCL_ERROR;
    }
    
    /* Create document object */
    TclGumboDoc* doc = (TclGumboDoc*)ckalloc(sizeof(TclGumboDoc));
    doc->output = output;
    doc->refcount = 1;
    doc->baseUrl = savedUrl;  /* Store the URL */
    
    /* Create command */
    char cmdName[64];
    snprintf(cmdName, sizeof(cmdName), "::gumbo::doc%d", docCounter++);
    
    TclGumboNodeCmd* docCmd = (TclGumboNodeCmd*)ckalloc(sizeof(TclGumboNodeCmd));
    docCmd->interp = interp;
    docCmd->doc = doc;
    docCmd->node = output->document;
    docCmd->cmd = Tcl_CreateObjCommand(interp, cmdName, GumboDoc_Cmd,
                                       (ClientData)docCmd, GumboDoc_Delete);
    
    Tcl_SetObjResult(interp, Tcl_NewStringObj(cmdName, -1));
    return TCL_OK;
}

/* Embedded TCL utility functions */
#include "gumbo_tcl.h"

/*
 * Package initialization
 */
int Tclgumbo_Init(Tcl_Interp *interp) {
    if (Tcl_InitStubs(interp, "8.5", 0) == NULL) {
        return TCL_ERROR;
    }
    
    /* Create namespace */
    Tcl_Eval(interp, "namespace eval ::gumbo {}");
    
    /* Register commands */
    Tcl_CreateObjCommand(interp, "::gumbo::parse", Gumbo_ParseCmd, NULL, NULL);
    Tcl_CreateObjCommand(interp, "::gumbo::parseFile", Gumbo_ParseFileCmd, NULL, NULL);
    Tcl_CreateObjCommand(interp, "::gumbo::parseUrl", Gumbo_ParseUrlCmd, NULL, NULL);
    
    /* Load embedded utility functions */
    Tcl_Eval(interp, gumbo_tcl_script);
    
    /* Provide package */
    if (Tcl_PkgProvide(interp, "Tclgumbo", TCLGUMBO_VERSION) != TCL_OK) {
        return TCL_ERROR;
    }
    
    return TCL_OK;
}

/*
 * Safe interpreter initialization
 */
int Tclgumbo_SafeInit(Tcl_Interp *interp) {
    /* For now, same as regular init - could restrict file operations */
    return Tclgumbo_Init(interp);
}
