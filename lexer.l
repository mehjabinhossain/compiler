%{
#include "parser.tab.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct {
    char lexeme[50];
    char type[20];
} token_t;

token_t tokenList[500];
int tokenCount = 0;

void addToken(const char* lexeme, const char* type) {
    strcpy(tokenList[tokenCount].lexeme, lexeme);
    strcpy(tokenList[tokenCount].type, type);
    tokenCount++;
}

void printTokenTable() {
    printf("\n--- Token Table ---\n");
    printf("%-20s | %-10s\n", "Lexeme", "Token Type");
    printf("--------------------|------------\n");
    for(int i=0;i<tokenCount;i++) {
        printf("%-20s | %-10s\n", tokenList[i].lexeme, tokenList[i].type);
    }
    printf("\n");
}

%}

%%

"int"        { addToken("int","KEYWORD"); return INT; }
"print"      { addToken("print","KEYWORD"); return PRINT; }
"if"         { addToken("if","KEYWORD"); return IF; }
"else"       { addToken("else","KEYWORD"); return ELSE; }
"return"     { addToken("return","KEYWORD"); return RETURN; }

[a-zA-Z_][a-zA-Z0-9_]* {
    yylval.sval = strdup(yytext);
    addToken(yytext,"IDENTIFIER");
    return ID;
}

[0-9]+ {
    yylval.ival = atoi(yytext);
    addToken(yytext,"NUMBER");
    return NUMBER;
}

"=="         { addToken("==","OPERATOR"); return EQ; }
"!="         { addToken("!=","OPERATOR"); return NE; }
"<="         { addToken("<=","OPERATOR"); return LE; }
">="         { addToken(">=","OPERATOR"); return GE; }

"="          { addToken("=","OPERATOR"); return ASSIGN; }
";"          { addToken(";","SEMICOLON"); return SEMICOLON; }
"("          { addToken("(","LPAREN"); return LPAREN; }
")"          { addToken(")","RPAREN"); return RPAREN; }
"{"          { addToken("{","LBRACE"); return LBRACE; }
"}"          { addToken("}","RBRACE"); return RBRACE; }
","          { addToken(",","COMMA"); return COMMA; }

"+"          { addToken("+","OPERATOR"); return '+'; }
"-"          { addToken("-","OPERATOR"); return '-'; }
"*"          { addToken("*","OPERATOR"); return '*'; }
"/"          { addToken("/","OPERATOR"); return '/'; }
"<"          { addToken("<","OPERATOR"); return '<'; }
">"          { addToken(">","OPERATOR"); return '>'; }

[ \t\r\n]+   { /* skip whitespace */ }

.            { addToken(yytext,"UNKNOWN"); }

%%

int yywrap(void) { return 1; }
