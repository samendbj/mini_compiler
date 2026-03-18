%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "ast.h"

int yylex(void);
void yyerror(const char *s);

extern int yylineno;

typedef struct {
    char *id;
    int value;
} Var;

Var vars[100];
int varCount = 0;

Var* getVar(char *id) {
    for (int i = 0; i < varCount; i++)
        if (strcmp(vars[i].id, id) == 0) return &vars[i];
    vars[varCount].id    = strdup(id);
    vars[varCount].value = 0;
    return &vars[varCount++];
}

int eval(ASTNode* node) {
    if (!node) return 0;

    if (strcmp(node->type, "NUMBER")     == 0) return node->value;
    if (strcmp(node->type, "IDENTIFIER") == 0) return getVar(node->id)->value;

    if (strcmp(node->type, "ASSIGN") == 0) {
        int val = eval(node->right);
        getVar(node->left->id)->value = val;
        return val;
    }

    if (strcmp(node->type, "PLUS")  == 0) return eval(node->left) + eval(node->right);
    if (strcmp(node->type, "MINUS") == 0) return eval(node->left) - eval(node->right);
    if (strcmp(node->type, "MULT")  == 0) return eval(node->left) * eval(node->right);
    if (strcmp(node->type, "DIV")   == 0) {
        int divisor = eval(node->right);
        if (divisor == 0) { fprintf(stderr, "Runtime error: division by zero\n"); exit(1); }
        return eval(node->left) / divisor;
    }

    if (strcmp(node->type, "EQEQ") == 0) return eval(node->left) == eval(node->right);
    if (strcmp(node->type, "NEQ")  == 0) return eval(node->left) != eval(node->right);
    if (strcmp(node->type, "LT")   == 0) return eval(node->left) <  eval(node->right);
    if (strcmp(node->type, "GT")   == 0) return eval(node->left) >  eval(node->right);
    if (strcmp(node->type, "LEQ")  == 0) return eval(node->left) <= eval(node->right);
    if (strcmp(node->type, "GEQ")  == 0) return eval(node->left) >= eval(node->right);

    if (strcmp(node->type, "IF") == 0) {
        if (eval(node->left)) eval(node->right);
        else                  eval(node->third);
        return 0;
    }

    if (strcmp(node->type, "WHILE") == 0) {
        while (eval(node->left)) eval(node->right);
        return 0;
    }

    if (strcmp(node->type, "SEQ") == 0) {
        eval(node->left);
        eval(node->right);
        return 0;
    }

    if (strcmp(node->type, "PRINT") == 0) {
        int val = eval(node->left);
        printf("\033[0;32m%d\033[0m\n", val);
        return val;
    }

    return 0;
}
%}

%code requires {
    #include "ast.h"
}

%union {
    int num;
    char *id;
    ASTNode *node;
}

%token <num> NUMBER
%token <id>  IDENTIFIER
%token IF ELSE WHILE PRINT
%token EQUAL EQEQ NEQ LT GT LEQ GEQ
%token SEMICOLON LPAREN RPAREN LBRACE RBRACE
%token PLUS MINUS MULT DIV

%type <node> stmt stmt_list expr print_stmt assign_stmt if_stmt while_stmt block

%nonassoc LOWER_THAN_ELSE
%nonassoc ELSE

%left EQEQ NEQ
%left LT GT LEQ GEQ
%left PLUS MINUS
%left MULT DIV

%%

program:
    stmt_list
;

stmt_list:
    stmt_list stmt  { $$ = createNode("SEQ", NULL, 0, $1, $2, NULL); }
  | stmt            { $$ = $1; }
;

stmt:
    assign_stmt
  | print_stmt
  | if_stmt
  | while_stmt
;

block:
    LBRACE stmt_list RBRACE { $$ = $2; }
;

if_stmt:
    IF LPAREN expr RPAREN block %prec LOWER_THAN_ELSE {
        $$ = createNode("IF", NULL, 0, $3, $5, NULL);
        eval($$);
    }
  | IF LPAREN expr RPAREN block ELSE block {
        $$ = createNode("IF", NULL, 0, $3, $5, $7);
        eval($$);
    }
;

while_stmt:
    WHILE LPAREN expr RPAREN block {
        $$ = createNode("WHILE", NULL, 0, $3, $5, NULL);
        eval($$);
    }
;

assign_stmt:
    IDENTIFIER EQUAL expr SEMICOLON {
        ASTNode *id_node = createNode("IDENTIFIER", $1, 0, NULL, NULL, NULL);
        $$ = createNode("ASSIGN", NULL, 0, id_node, $3, NULL);
        eval($$);
    }
;

print_stmt:
    PRINT LPAREN expr RPAREN SEMICOLON {
        $$ = createNode("PRINT", NULL, 0, $3, NULL, NULL);
        eval($$);
    }
;

expr:
    expr PLUS  expr { $$ = createNode("PLUS",  NULL, 0, $1, $3, NULL); }
  | expr MINUS expr { $$ = createNode("MINUS", NULL, 0, $1, $3, NULL); }
  | expr MULT  expr { $$ = createNode("MULT",  NULL, 0, $1, $3, NULL); }
  | expr DIV   expr { $$ = createNode("DIV",   NULL, 0, $1, $3, NULL); }
  | expr EQEQ  expr { $$ = createNode("EQEQ",  NULL, 0, $1, $3, NULL); }
  | expr NEQ   expr { $$ = createNode("NEQ",   NULL, 0, $1, $3, NULL); }
  | expr LT    expr { $$ = createNode("LT",    NULL, 0, $1, $3, NULL); }
  | expr GT    expr { $$ = createNode("GT",    NULL, 0, $1, $3, NULL); }
  | expr LEQ   expr { $$ = createNode("LEQ",   NULL, 0, $1, $3, NULL); }
  | expr GEQ   expr { $$ = createNode("GEQ",   NULL, 0, $1, $3, NULL); }
  | NUMBER          { $$ = createNode("NUMBER",     NULL, $1, NULL, NULL, NULL); }
  | IDENTIFIER      { $$ = createNode("IDENTIFIER", $1,   0, NULL, NULL, NULL); }
  | LPAREN expr RPAREN { $$ = $2; }
;

%%

void yyerror(const char *s) {
    fprintf(stderr, "\033[0;31mError on line %d: %s\033[0m\n", yylineno, s);
}

int main(int argc, char **argv) {
    if (argc < 2) {
        printf("Usage: %s <source_file>\n", argv[0]);
        return 1;
    }
    FILE *fp = fopen(argv[1], "r");
    if (!fp) { perror("Cannot open file"); return 1; }
    extern FILE *yyin;
    yyin = fp;
    yyparse();
    fclose(fp);
    return 0;
}