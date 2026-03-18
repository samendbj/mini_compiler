CC      = gcc
CFLAGS  = -Wall -g

all: compiler

compiler: parser.tab.c parser.tab.h lex.yy.c
	$(CC) $(CFLAGS) -o compiler parser.tab.c lex.yy.c -lfl

parser.tab.c parser.tab.h: parser.y
	bison -d parser.y

lex.yy.c: lexer.l parser.tab.h
	flex lexer.l

clean:
	rm -f compiler parser.tab.c parser.tab.h lex.yy.c

run: compiler
	./compiler test_program.txt
