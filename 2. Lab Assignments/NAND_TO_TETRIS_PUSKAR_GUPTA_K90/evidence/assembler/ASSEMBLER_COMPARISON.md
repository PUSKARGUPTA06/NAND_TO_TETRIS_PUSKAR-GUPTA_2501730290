# Assembler Verification Notes — K=90

The Python assembler performs two passes: it first resolves labels and then translates A- and C-instructions. New variables are allocated from RAM[16]. Because roll number 2501730290 gives K=90 and K mod 3 = 0, the assembler also writes `symbols.txt` containing predefined symbols, labels, and variables with their addresses and types.

To verify:
1. Run `python assembler.py test_programs/SymbolTableTest.asm`.
2. Open the generated `test_programs/symbols.txt` and confirm it lists `LOOP`, `END`, `count`, and `result`.
3. Compare `Add.hack`, `Max.hack`, `Rect.hack`, and `Pong.hack` against the official assembler outputs before claiming bit-for-bit equivalence.
