%option yylineno

%{
#include "parser.tab.h"
#include <stdlib.h>
#include <stdio.h>

int yywrap(void);
%}

DIGIT       [0-9]
ID          [a-zA-Z][a-zA-Z0-9]*

%%

"if"        { return IF; }
"else"      { return ELSE; }
"while"     { return WHILE; }
"print"     { return PRINT; }

{DIGIT}+    { yylval.num = atoi(yytext); return NUMBER; }
{ID}        { yylval.id = strdup(yytext); return IDENTIFIER; }

"=="        { return EQEQ; }
"!="        { return NEQ; }
"<="        { return LEQ; }
">="        { return GEQ; }
"<"         { return LT; }
">"         { return GT; }
"="         { return EQUAL; }
";"         { return SEMICOLON; }
"("         { return LPAREN; }
")"         { return RPAREN; }
"{"         { return LBRACE; }
"}"         { return RBRACE; }
"+"         { return PLUS; }
"-"         { return MINUS; }
"*"         { return MULT; }
"/"         { return DIV; }

[ \t\n]+    ;   // ignore whitespace (yylineno counts newlines automatically)
.           { return yytext[0]; }

%%

int yywrap(void) { return 1; }

