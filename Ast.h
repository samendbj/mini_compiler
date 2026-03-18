#ifndef AST_H
#define AST_H

#include <stdlib.h>
#include <string.h>

typedef struct ASTNode {
    char *type;
    char *id;
    int value;
    struct ASTNode *left;
    struct ASTNode *right;
    struct ASTNode *third;
} ASTNode;

static inline ASTNode* createNode(char *type, char *id, int value,
                                   ASTNode *left, ASTNode *right, ASTNode *third) {
    ASTNode* node = malloc(sizeof(ASTNode));
    node->type  = type;
    node->id    = id ? strdup(id) : NULL;
    node->value = value;
    node->left  = left;
    node->right = right;
    node->third = third;
    return node;
}

#endif
