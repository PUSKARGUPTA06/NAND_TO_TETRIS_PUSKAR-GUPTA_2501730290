# NAND TO TETRIS CAPSTONE PROJECT REPORT
## MAKE THE COMPUTER DRAW A BOX

---

### PAGE 1 — PROJECT OVERVIEW

#### Course Information
- **Course Name:** Nand to Tetris – I
- **Course Code:** ETCNTC301 / ETCCNT301
- **Institution:** School of Engineering & Technology, K.R. Mangalam University
- **Assessment Scheme:** Capstone Project (10 Marks, Individual Work)
- **Academic Semester:** Odd Semester 2026–2027

#### Student Information
- **Student Name:** Puskar Gupta
- **University Roll Number:** 2501730290
- **Personal Number K:** **90** (Calculated as the last two digits of University Roll Number `2501730290`)

#### Personal Parameter Calculations
| Parameter | Formula | Calculated Value |
| :--- | :--- | :--- |
| **Roll Number** | Given Roll Number | `2501730290` |
| **Personal Number K** | Last two digits of Roll Number | **90** |
| **K mod 3** | $90 \pmod 3$ | **0** (Feature: Export labels and variables to symbols.txt) |
| **K mod 4** | $90 \pmod 4$ | **2** |
| **Box Starting Row** | $K$ | **Row 90** |
| **Box Height** | Fixed Specification | **20 screen rows** (Rows 90 to 109) |
| **Box Width in Pixels** | $16 \times ((K \bmod 4) + 1)$ | $16 \times (2 + 1) =$ **48 pixels** (Cols 0 to 47) |
| **16-bit Words per Row** | $(K \bmod 4) + 1$ | **3 words** |
| **Starting Screen Address** | $\text{SCREEN} + (32 \times K)$ | $16384 + (32 \times 90) =$ **19264** |
| **Ending Screen Row** | $K + 19$ | $90 + 19 =$ **Row 109** |
| **Ending Screen Address** | $\text{SCREEN} + (32 \times 109) + 2$ | $16384 + 3488 + 2 =$ **19874** |

#### Project Objective
The objective of this Capstone Project is to design, construct, integrate, and verify a complete working computer system from fundamental logic gates up to an interactive assembly language application. The project encompasses three primary milestones:
1. **Part A (Hardware Layer):** Building and verifying the Hack Computer platform in Hardware Description Language (HDL), integrating `CPU.hdl`, `Memory.hdl`, and `Computer.hdl`.
2. **Part B (Software Toolchain Layer):** Developing an independent, fully-featured two-pass Hack Assembler in Python (`assembler.py`) supporting predefined symbols, label resolution, dynamic variable allocation starting at RAM[16], and a customized diagnostic feature ($K \bmod 3 = 0$: Symbol Table Export).
3. **Part C (Application Layer):** Authoring `Box.asm` in Hack Assembly Language to continuously monitor the keyboard register (`KBD`, RAM[24576]), dynamically drawing a 48×20 black box starting at Row 90 while any key is pressed, and cleanly erasing it when released.

#### The Hack Computer Architecture
The Hack computer is a 16-bit Von Neumann architecture consisting of a Central Processing Unit (CPU), an instruction memory (ROM32K), and a unified data memory space (Memory, 32K words) encompassing 16K of General RAM, 8K of Memory-Mapped Screen space (256 rows × 512 pixels), and a Memory-Mapped Keyboard input register.

---

### PAGE 2 — COMPUTER ARCHITECTURE AND ASSEMBLER

#### 1. Hardware Architecture Implementation

##### A. CPU.hdl
The Hack CPU integrates an Arithmetic Logic Unit (ALU), two programmer-visible 16-bit registers (A-register and D-register), a 15-bit Program Counter (PC), and comprehensive decoding logic.
- **Instruction Decoding:** Bit 15 determines the instruction class. A `0` indicates an A-instruction (`@value`), loading a 15-bit constant into the A-register. A `1` signifies a C-instruction (`111accccccdddjjj`), controlling the ALU operation (`c1..c6`), source selection (`a`), destinations (`d1..d3`), and jump conditions (`j1..j3`).
- **ALU and Multiplexing:** The ALU computes operations between the D-register (x-input) and either the A-register or external memory `inM` (y-input, selected by bit 12).
- **Control Flags and Program Counter:** Destination bits route results to `outM` (writeM if d3=1), `D-register` (load if d2=1), and `A-register` (load if d1=1 or A-instruction). Jump logic checks ALU zero (`zr`) and negative (`ng`) status against jump bits (`j1, j2, j3`), setting `PC.load=1` upon taken branch; otherwise, `PC.inc=1`. Reset asserts `PC=0`.

##### B. Memory.hdl
`Memory.hdl` manages the 32K address space through address decoding:
- `address[14] == 0`: Routes reads/writes to `RAM16K` (0 to 16383 / `0x0000` to `0x3FFF`).
- `address[14..13] == 10`: Routes reads/writes to `Screen` (16384 to 24575 / `0x4000` to `0x5FFF`).
- `address[14..13] == 11`: Routes reads from the `Keyboard` register (24576 / `0x6000`). Keyboard is read-only; write attempts are safely sinked.
- Output multiplexing is performed using `Mux4Way16` driven by `address[13..14]`.

##### C. Computer.hdl
`Computer.hdl` unifies the top-level system:
- `ROM32K` addresses instructions via `CPU.pc` and delivers `instruction` to the CPU.
- `CPU` reads `Memory.out` via `inM`, emits computed values via `outM`, drives memory write enables via `writeM`, and directs addresses via `addressM`.
- System reset pin connects directly to `CPU.reset`, initiating execution from ROM[0].

#### 2. Two-Pass Python Assembler (`assembler.py`)

The assembler converts Hack assembly programs into 16-bit binary machine code without external dependencies:
- **First Pass (Label Resolution):** The assembler strips comments and whitespace while preserving original 1-based source line numbers. When a label `(LABEL)` is encountered, it is bound to the current ROM instruction address without advancing the counter.
- **Second Pass (Code Generation & Variable Allocation):**
  - **A-instructions (`@symbol`):** Constants (e.g., `@19264`) are directly converted to 15-bit binary with a leading `0`. Predefined symbols (`SCREEN`, `KBD`, `R0-R15`, `SP`, `LCL`, `ARG`, `THIS`, `THAT`) and labels are resolved to their mapped addresses. Unseen user symbols are dynamically allocated sequential RAM addresses starting at `RAM[16]`.
  - **C-instructions (`dest=comp;jump`):** Mnemonic fields are parsed and encoded using the standard Hack binary translation tables, prefixed by `111`.

#### 3. Personal K-Based Feature ($K \bmod 3 = 0$: Symbol Table Export)
Because $K = 90$ and $90 \bmod 3 = 0$, the assembler writes a `symbols.txt` file after assembly. The file lists predefined symbols, labels discovered in the first pass, and variables allocated during the second pass, together with each symbol's numeric address and category. This makes the assembler's symbol resolution easy to inspect and verify.
---

### PAGE 3 — BOX PROGRAM (`Box.asm`)

#### 1. Geometric and Memory Calculations for $K = 90$
- **Screen Geometry:** 256 rows × 512 pixels. Each row contains 32 words; each word represents 16 horizontal pixels.
- **Box Dimensions:**
  - Starting row = $K = 90$.
  - Height = 20 screen rows (Rows 90 to 109 inclusive).
  - Width = $16 \times ((K \bmod 4) + 1) = 16 \times (2 + 1) = 48$ pixels (Columns 0 to 47).
  - Words per row = 3 (Words 0, 1, and 2).
- **Memory Address Mapping:**
  - Row 90 starts at: $\text{SCREEN} + (32 \times 90) = 16384 + 2880 = \mathbf{19264}$.
  - Row 109 starts at: $\text{SCREEN} + (32 \times 109) = 16384 + 3488 = \mathbf{19872}$.
  - Ending word of the box (Row 109, Word 2) = $19872 + 2 = \mathbf{19874}$.
#### 2. Keyboard Input and Dynamic Display Algorithm
The program executes an infinite real-time polling loop:
```text
                  +-------------------------+
                  |    Read RAM[KBD]        |
                  |     (Addr 24576)        |
                  +------------+------------+
                               |
                        [KBD == 0 ?]
                        /          \
                   YES /            \ NO (Key Pressed)
                      v              v
            +----------------+ +-----------------+
            | Set color = 0  | | Set color = -1  |
            | (White/Erase)  | | (Black/Draw)    |
            +-------+--------+ +--------+--------+
                    \                  /
                     \                /
                      v              v
              +-------------------------------+
              | row_addr = 19264 (Row 90)     |
              | rows_left = 20                |
              +---------------+---------------+
                              |
                     +--------v--------+
            +------->| rows_left <= 0? |----+ YES (Finished Frame)
            |        +--------+--------+    |
            |              NO |             v
            |                 v      +---------------+
            |  RAM[row_addr]     = color     | Jump back to  |
            |  RAM[row_addr + 1] = color     |  MAIN_LOOP    |
             |  RAM[row_addr + 2] = color     |               |
            |  row_addr  = row_addr + 32     +---------------+
            |  rows_left = rows_left - 1
            +-----------------+
```

#### 3. Hack Assembly Implementation Highlights
- **Keyboard Detection:**
  ```assembly
  (MAIN_LOOP)
      @KBD
      D=M
      @KEY_PRESSED
      D;JNE
  (KEY_RELEASED)
      @color
      M=0
      @DRAW_BOX
      0;JMP
  (KEY_PRESSED)
      @color
      M=-1
  ```
- **Row Drawing & Pointer Arithmetic:**
  ```assembly
  (ROW_LOOP)
      @rows_left
      D=M
      @MAIN_LOOP
      D;JLE
      @color
      D=M
      @row_addr
      A=M
      M=D         // Word 0 (Cols 0..15)
      @row_addr
      A=M+1
      M=D         // Word 1 (Cols 16..31)
      @row_addr
      A=M
      A=A+1
      A=A+1
      M=D         // Word 2 (Cols 32..47)
      @32
      D=A
      @row_addr
      M=D+M       // Advance by 32 words to next row
      @rows_left
      M=M-1
      @ROW_LOOP
      0;JMP
  ```

---

### PAGE 4 — TESTING, VERIFICATION AND LEARNING

#### 1. Hardware (Part A)
The starter repository includes `CPU.hdl`, `Memory.hdl`, `Computer.hdl`, their test scripts, and comparison files. These files were retained as the hardware foundation for this personalized project. Re-run the official Hardware Simulator tests (`CPU.tst`, `Memory.tst`, `ComputerAdd.tst`, `ComputerMax.tst`, and `ComputerRect.tst`) and record the actual results before submission.

#### 2. Assembler (Part B)
The included Python assembler was run on the personalized `Box.asm` and generated 43 sixteen-bit machine instructions. It also generated `symbols.txt`, which lists predefined symbols, labels, and allocated variables with their addresses and categories. The separate `test_programs/SymbolTableTest.asm` can be used to inspect symbol export for a small example.

Before claiming equivalence with the official assembler, run the supplied `Add.asm`, `Max.asm`, `Rect.asm`, and `Pong.asm` programs through both assemblers and compare the resulting `.hack` files.

#### 3. Box Program (Part C)
A local instruction-level check of `Box.hack` confirmed the expected screen-memory behavior:
- The rectangle begins at address `19264` (row 90, word 0).
- Each of rows 90 through 109 uses three consecutive screen words (48 pixels).
- While a key is pressed, the selected words become `-1` (black).
- When the key is released, those words return to `0` (white).
- The adjacent boundary words remain unchanged.

`BoxTest.tst` and `BoxTest.cmp` are included for the official Nand2Tetris CPU Emulator. Run the test there and capture your own screenshots; official simulator screenshots are not included in this archive.

#### 4. Mistake Diagnosed
An important Hack assembly detail is that the ALU computation mnemonic is `D+M`, not `M+D`. The ALU's x-input is the D-register and its y-input is selected from A or M, so the assembler accepts the supported mnemonic ordering. The row-pointer update therefore uses `M=D+M` to add 32 to the current screen address.

#### 5. Conclusion
This personalized version uses roll number `2501730290`, so `K=90`, `K mod 3=0`, and `K mod 4=2`. The box program is configured for a 48×20 rectangle at rows 90–109, and the assembler exports its symbol table to `symbols.txt`. Complete the official simulator runs and add screenshots before final academic submission.
