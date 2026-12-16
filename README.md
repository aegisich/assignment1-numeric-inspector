# Assignment 1: Numeric Data Inspector

## A. Project Overview

The main goal of this assignment was to understand how assembly language works, including how numbers are stored in memory, how registers are used, and how the processor performs simple calculations.

The Numeric Data Inspector program starts by declaring several variables of different sizes. It then loads their values into registers and copies them into new memory locations. After that, it performs addition, subtraction, multiplication, unsigned division and one calculation with a negative number. The results are saved in memory and checked using the SASM debugger.

## B. Environment and Program Structure

The program was written, run and debugged in SASM (Simple Assembly IDE) using NASM (Netwide Assembler), x86-64 mode and Intel syntax.

The program is divided into three sections, each with its own purpose:

| Section | Purpose |
|---|---|
| `.data` | Declaring variables that already have initial values. |
| `.bss` | Reserving memory for values and results that will be stored later. |
| `.text` | Writing the instructions that the processor executes. |

The line `global main` makes the name `main` visible to the linker so that the runtime can find it. The label `main:` marks the beginning of the main function. At the end, the program uses `xor rax, rax` to set RAX to zero and `ret` to return to the caller. This is similar to writing `return 0;` at the end of a C++ main function.

A register is a small and fast storage location inside the CPU. A memory location, on the other hand, is accessed through an address. Registers hold temporary values and are used for calculations, while memory holds the original variables and the saved results.

RIP (Instruction Pointer) keeps track of the address of the next instruction to be executed. General-purpose registers such as RAX, RBX, RCX, RDX, RSI and RDI can hold numbers, addresses and intermediate results. In this program, they are mainly used for transferring values and performing arithmetic.

## C. Data Representation

### Binary, decimal and hexadecimal

The main difference between these number systems is their base. Binary uses base 2, so it only contains 0 and 1. Decimal uses base 10 and is the number system we normally use in everyday life. Hexadecimal uses base 16, which includes the digits 0–9 and the letters A–F.

Hexadecimal is useful in assembly because one hexadecimal digit represents four bits. This makes long binary numbers easier to read.

For example, the decimal number 42 can be written as:

- Decimal: `42`
- Binary: `00101010` (8 bits)
- Hexadecimal: `0x2A`

All three represent the same number. They are just different ways of writing it.

### Data sizes and declarations

The following variables are declared in the `.data` section:

| Variable | Directive | Bytes | Bits | Initial value |
|---|---|---:|---:|---|
| `byte_value` | `db` | 1 | 8 | `0x2A` |
| `word_value` | `dw` | 2 | 16 | `0x1234` |
| `dword_value` | `dd` | 4 | 32 | `0x12345678` |
| `qword_value` | `dq` | 8 | 64 | `0x1122334455667788` |
| `first_number` | `dq` | 8 | 64 | 125 |
| `second_number` | `dq` | 8 | 64 | 8 |
| `signed_number` | `dq` | 8 | 64 | -37 |

The abbreviations `db`, `dw`, `dd` and `dq` stand for Define Byte, Define Word, Define Doubleword and Define Quadword. The difference between them is how many bytes they allocate for a value. A byte is 8 bits, a word is 16 bits, a doubleword is 32 bits, and a quadword is 64 bits.

The constant `MULTIPLIER equ 3` is also declared. A variable declared with `dq`, for example, occupies memory and its value can be changed during execution. A constant defined with `equ` does not reserve memory. It gives the assembler a fixed value to use. `MULTIPLIER` is included as required by the assignment, although the main arithmetic operations use `first_number` and `second_number` instead.

The new variables in `.bss` use `resq 1` (Reserve Quadword), which reserves one block of 8 bytes. This size is suitable for the copied values and arithmetic results because they are stored from 64-bit registers.

### Signed and unsigned integers

Unsigned integers can represent zero and positive numbers. Signed integers can also represent negative numbers. With 64 bits, an unsigned integer has a range from 0 to 2^64 - 1, while a signed integer has a range from -2^63 to 2^63 - 1.

Negative integers are stored using two's complement. To represent the negative of a positive number, all its bits are inverted and then 1 is added. The number of bits must stay the same throughout this process.

For example, in this program, -37 is represented in 64-bit hexadecimal as `0xFFFFFFFFFFFFFFDB`. After adding 8, the result becomes -29, which is represented as `0xFFFFFFFFFFFFFFE3`. These hexadecimal values may look like very large positive numbers, but when interpreted as signed 64-bit integers, they represent negative numbers.

### Little-endian byte ordering

The x86-64 architecture uses little-endian byte ordering. This means that the least significant byte comes first in memory. It is a convention inherited from earlier x86 processors. One useful property of this arrangement is that the lower-order bytes of a number can be accessed at its starting address.

The following quadword is declared in the program:

```nasm
qword_value dq 0x1122334455667788
```

Its bytes are stored in this order:

| Address offset | Byte (hexadecimal) |
|---:|---|
| 0 | `88` |
| 1 | `77` |
| 2 | `66` |
| 3 | `55` |
| 4 | `44` |
| 5 | `33` |
| 6 | `22` |
| 7 | `11` |

So, from the lowest memory address to the highest, the order is `88 77 66 55 44 33 22 11`. What changes is the order of the bytes in memory, not the actual numerical value.

## D. Implementation and Results

### Data transfer

The data transfer part of the program uses two instructions: `MOV` (Move) and `MOVZX` (Move with Zero Extension).

`MOV` copies a value from one operand to another. `MOVZX` is useful when copying a smaller value into a larger register. It fills the unused upper bits of the destination with zeros.

For example, loading `byte_value` into RAX requires reading only one byte. RAX has 64 bits, so `MOVZX` fills the remaining 56 bits with zeros.

For `dword_value`, the program uses `mov ecx, [dword_value]` instead of `mov rcx, [dword_value]`. ECX is 32 bits, which matches the size of the variable. Writing to ECX also clears the upper 32 bits of RCX automatically. Using RCX directly would read 8 bytes instead of 4.

### Register operands and memory operands

A register operand refers to a register such as RAX. A memory operand refers to a location in memory and is written using square brackets in these instructions.

The following example shows both types of operands:

```nasm
movzx rax, byte [byte_value]
mov [stored_byte], rax
```

The first instruction copies the original value from memory into RAX. The second instruction copies it from RAX into `stored_byte`. Ordinary `MOV` does not support two memory operands, so a register is used between the two memory locations. The original value stays unchanged.

### Checking the transferred values

The transferred values were checked using the Registers and Memory windows in the SASM debugger.

| Original variable | Register | Stored variable | Expected | Actual |
|---|---|---|---:|---:|
| `byte_value` | RAX | `stored_byte` | 42 | 42 |
| `word_value` | RBX | `stored_word` | 4660 | 4660 |
| `dword_value` | RCX | `stored_dword` | 305419896 | 305419896 |
| `qword_value` | RDX | `stored_qword` | 1234605616436508552 | 1234605616436508552 |
| `first_number` | RSI | `stored_first` | 125 | 125 |
| `second_number` | RDI | `stored_second` | 8 | 8 |

As shown in the screenshot below, all six values in the registers and the new memory locations match the expected values.

![Data transfer verification](docs/screenshots/01_data_transfer.png)

### Arithmetic operations

The next part of the program uses `first_number` (125) and `second_number` (8) to perform basic calculations. The variable `signed_number` (-37) is used for signed addition.

| Instruction | Purpose in the program |
|---|---|
| `ADD` | To add two numbers and keep the result in the destination register. |
| `SUB` | To subtract one number from another. |
| `IMUL` | To multiply two integers using signed multiplication. |
| `DIV` | To perform unsigned division and get both the quotient and the remainder. |
| `XOR` | To clear RDX before division and RAX before returning from the program. |

Addition, subtraction and multiplication store their results in the first operand in the instruction forms used here. Division works differently. For 64-bit unsigned division, the CPU treats RDX and RAX together as a 128-bit dividend. Before executing `div rcx`, RAX holds 125, RCX holds 8, and RDX is cleared using `xor rdx, rdx`. After division, RAX contains the quotient and RDX contains the remainder. Both results are saved in separate memory locations.

For the signed operation, the normal `ADD` instruction is used to add -37 and 8. There was no need for a separate signed addition instruction because negative integers are already represented using two's complement.

### Checking the arithmetic results

A separate quadword is reserved in `.bss` for each result. The values were checked in the debugger after all calculations were finished.

| Operation | Memory variable | Expected | Actual |
|---|---|---:|---:|
| 125 + 8 | `addition` | 133 | 133 |
| 125 - 8 | `subtraction` | 117 | 117 |
| 125 * 8 | `multiplication` | 1000 | 1000 |
| 125 / 8 (quotient) | `quotient` | 15 | 15 |
| 125 % 8 (remainder) | `remainder` | 5 | 5 |
| -37 + 8 | `signed_operation` | -29 | -29 |

The screenshot below shows that every arithmetic result matches the expected value. RAX contains the quotient (15), RDX contains the remainder (5), and RDI contains the signed result (-29). The negative result is also visible in hexadecimal as `0xFFFFFFFFFFFFFFE3`.

![Arithmetic results and signed integer verification](docs/screenshots/02_arithmetic_results.png)

## E. Instructions to Assemble and Run

To run and verify the program in SASM:

1. Install and open SASM.
2. Go to Settings > Build and select NASM as the assembler and x64 as the execution mode.
3. Open the `src/numeric_inspector.asm` file in SASM.
4. Build and run the program. You do not need to enter any numbers because the original values are already declared in the code.
5. To check the data transfer, start debugging with a breakpoint after the transfer instructions but before the calculations begin.
6. Open the Registers and Memory windows and check the loaded registers and the values stored in `.bss`.
7. Set another breakpoint before the final `PRINT_DEC` instruction and check all the arithmetic results. For the stored variables and arithmetic results, select the quadword (`q`) size in the Memory window.
8. Continue execution until the program finishes.

The program includes `io64.inc` and uses `PRINT_DEC` to print the signed result to the console. This is only for output and is not needed for the calculations. The actual verification is done through the SASM debugger.

## F. Reflection

Before starting this assignment, I had almost no experience with assembly language. Coming from C++, working directly with registers and memory took some getting used to. In C++, copying a variable or performing a calculation can be done in a single line. In assembly, these operations involve paying attention to where each value is stored, how many bytes it occupies and which instruction is appropriate. The assignment helped me understand the purpose of the different program sections and the relationship between registers, memory and instructions.

The main challenges were using `MOVZX` with the correct memory size, understanding the difference between ECX and RCX, and preparing the registers for unsigned division. The debugger made these concepts easier to understand because the changes in registers and memory could be seen after each instruction. Overall, I gained a better understanding of how the processor carries out operations that are usually handled automatically in high-level languages.

