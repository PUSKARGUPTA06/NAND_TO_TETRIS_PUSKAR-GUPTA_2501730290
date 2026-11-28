// Nand to Tetris - Capstone Project
// Student: Puskar Gupta | Roll Number: 2501730290
// Personal parameter: K = 90; K mod 3 = 0; K mod 4 = 2
// Box: starts at row 90, height 20 rows, width 48 pixels (3 words)
// Start address = SCREEN + 32*K = 16384 + 2880 = 19264
// Last row = 109; last word address = 16384 + 32*109 + 2 = 19874
// While a key is pressed, draw black; when released, erase the box.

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

(DRAW_BOX)
    @19264
    D=A
    @row_addr
    M=D
    @20
    D=A
    @rows_left
    M=D

(ROW_LOOP)
    @rows_left
    D=M
    @MAIN_LOOP
    D;JLE

    @color
    D=M
    @row_addr
    A=M
    M=D
    @row_addr
    A=M+1
    M=D
    @row_addr
    A=M
    A=A+1
    A=A+1
    M=D

    @32
    D=A
    @row_addr
    M=D+M
    @rows_left
    M=M-1
    @ROW_LOOP
    0;JMP
