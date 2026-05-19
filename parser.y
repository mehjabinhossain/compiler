%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* Flex input */
extern FILE* yyin;
int yylex(void);
void yyerror(const char* s);

/* Symbol Table */
typedef struct {
    char name[50];
    char scope[20];
    int value;
} sym_t;

sym_t symbolTable[100];
int symCount = 0;

void addSymbol(const char* name, const char* scope, int val) {
    strcpy(symbolTable[symCount].name, name);
    strcpy(symbolTable[symCount].scope, scope);
    symbolTable[symCount].value = val;
    symCount++;
}

void printSymbolTable() {
    printf("\n--- Symbol Table ---\n");
    printf("%-10s | %-10s | %-5s\n", "Name", "Scope", "Value");
    printf("-----------|-----------|------\n");
    for(int i=0;i<symCount;i++) {
        printf("%-10s | %-10s | %-5d\n", symbolTable[i].name,
               symbolTable[i].scope, symbolTable[i].value);
    }
    printf("\n");
}

/* TAC (Intermediate Code) */
typedef struct {
    char op[10];
    char arg1[20];
    char arg2[20];
    char res[20];
} tac_t;

tac_t tacList[200];
int tacCount = 0;

void addTAC(const char* op, const char* arg1, const char* arg2, const char* res) {
    strcpy(tacList[tacCount].op, op);
    strcpy(tacList[tacCount].arg1, arg1? arg1:"");
    strcpy(tacList[tacCount].arg2, arg2? arg2:"");
    strcpy(tacList[tacCount].res, res? res:"");
    tacCount++;
}

void printTAC() {
    printf("\n--- Three Address Code (TAC) ---\n");
    printf("%-5s | %-5s | %-5s | %-5s\n", "Op", "Arg1", "Arg2", "Res");
    printf("------|------|------|------\n");
    for(int i=0;i<tacCount;i++) {
        printf("%-5s | %-5s | %-5s | %-5s\n",
               tacList[i].op, tacList[i].arg1, tacList[i].arg2, tacList[i].res);
    }
    printf("\n");
}

%}

%union {
    int ival;
    char* sval;
}

%token <sval> ID
%token <ival> NUMBER
%token INT PRINT IF ELSE RETURN
%token ASSIGN SEMICOLON LPAREN RPAREN LBRACE RBRACE COMMA
%token EQ NE LE GE

%type <ival> expr

%%

program: statements ;

statements:
      /* empty */
    | statements statement
;

statement:
      INT ID SEMICOLON
        {
            addSymbol($2,"global",0);
            char buf[20]; sprintf(buf,"%d",0);
            addTAC("MOV",buf,NULL,$2);
        }
    | ID ASSIGN expr SEMICOLON
        {
            char buf1[20], buf2[20]; sprintf(buf1,"%d",$3);
            addTAC("MOV",buf1,NULL,$1);
        }
    | PRINT LPAREN expr RPAREN SEMICOLON
        {
            char buf[20]; sprintf(buf,"%d",$3);
            addTAC("PRINT",buf,NULL,NULL);
        }
    | RETURN expr SEMICOLON
        {
            char buf[20]; sprintf(buf,"%d",$2);
            addTAC("RETURN",buf,NULL,NULL);
        }
    | IF LPAREN expr RPAREN statement
    | IF LPAREN expr RPAREN statement ELSE statement
    | LBRACE statements RBRACE
;

expr:
      NUMBER { $$ = $1; }
    | ID { $$ = 0; } // For simplicity, treat variables as 0
    | expr '+' expr { $$ = $1 + $3; }
    | expr '-' expr { $$ = $1 - $3; }
    | expr '*' expr { $$ = $1 * $3; }
    | expr '/' expr { $$ = $1 / $3; }
    | LPAREN expr RPAREN { $$ = $2; }
;

%%

int main(int argc, char** argv) {
    if(argc > 1) yyin = fopen(argv[1],"r");
    yyparse();

    printTokenTable();
    printSymbolTable();
    printTAC();

    return 0;
}

void yyerror(const char* s) {
    fprintf(stderr,"Error: %s\n",s);
}
