// K mod 3 = 0: verify symbols.txt export for labels and variables.
@count
M=1
(LOOP)
@count
M=M-1
@LOOP
D;JGT
@result
M=D
(END)
@END
0;JMP
