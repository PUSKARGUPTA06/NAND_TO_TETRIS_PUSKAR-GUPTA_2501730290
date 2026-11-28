// CPU Emulator automated test script for Puskar Gupta's K=90 Box.hack
// Box spans rows 90..109 and columns 0..47 (three screen words per row).
load Box.hack,
output-file BoxTest.out,
compare-to BoxTest.cmp,
output-list RAM[24576]%D2.5.2 RAM[19263]%D2.5.2 RAM[19264]%D2.5.2 RAM[19265]%D2.5.2 RAM[19266]%D2.5.2 RAM[19267]%D2.5.2 RAM[19872]%D2.5.2 RAM[19873]%D2.5.2 RAM[19874]%D2.5.2 RAM[19875]%D2.5.2;

// Released: the selected rectangle should be white.
set RAM[24576] 0;
repeat 1000 {
  ticktock;
}
output;

// Pressed: all three words on each selected row should become black.
set RAM[24576] 75;
repeat 1000 {
  ticktock;
}
output;

// Released again: the rectangle should be cleared.
set RAM[24576] 0;
repeat 1000 {
  ticktock;
}
output;
