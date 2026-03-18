# 🛠️ Mini Compiler

A mini language interpreter built from scratch in C using **Flex** (lexer) and **Bison** (parser).  
It parses and executes a custom programming language that supports variables, arithmetic, conditionals, and loops.

---

## ✨ Features

- Integer variables and assignment
- Arithmetic operators: `+`, `-`, `*`, `/`
- Comparison operators: `==`, `!=`, `<`, `>`, `<=`, `>=`
- `if` / `else` statements
- `while` loops
- `print()` output
- Line-aware error messages

---

## 🚀 Getting Started

### Prerequisites

Make sure you have these installed:

```bash
sudo apt install flex bison gcc make   # Linux / WSL
```

### Build

```bash
make
```

### Run

```bash
./compiler your_program.txt
```

### Clean

```bash
make clean
```

---

## 📝 Language Syntax

```c
// Assign variables
x = 10;
y = 3;

// Print a value
print(x + y);       // Output: 13

// if / else
if (x > y) {
    print(1);
} else {
    print(0);
}

// while loop
i = 1;
while (i <= 5) {
    print(i);
    i = i + 1;
}
```

---

## 📂 Project Structure

```
minicompiler/
├── ast.h          # AST node definition
├── lexer.l        # Flex lexer (tokenizer)
├── parser.y       # Bison parser (grammar + interpreter)
├── Makefile       # Build automation
├── fibonacci.txt  # Example program
└── README.md
```

---

## 🔢 Example — Fibonacci

**`fibonacci.txt`**
```c
a = 0;
b = 1;
i = 0;

while (i <= 10) {
    print(a);
    temp = a + b;
    a = b;
    b = temp;
    i = i + 1;
}
```

**Output:**
```
0
1
1
2
3
5
8
13
21
34
55
```

---

## 🧰 Built With

- **C** — core implementation
- **Flex** — lexical analysis
- **Bison** — parsing and grammar
- **GCC** — compilation

---

## 👤 Author

**samendbj**  
[GitHub](https://github.com/samendbj)
