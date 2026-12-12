## Dec 12: Is the "YT" world on the old version?

**What we did:** The owner asked if their YouTube world ("YT") was made with an older game version that
lacks all 12 dungeons and 12 ruins. Claude copied the save to a scratch folder and had Godot read the copy
(the real save was never touched). The world is **cave layout 27** (Dec 5). Layout 28 (Dec 7) added all 12
dungeons, and new worlds now get layout 29 (plus the Great Hall behind the Kingdom Door). The 12 ruins have
been there since layout 20, so YT has them. It has 7 of the 12 dungeons.

**Hurdles:** The save file is zstd-packed, and Python had no zstd library, so Claude used Godot's own
headless script mode to read it. Godot isn't on PATH on the PC; its path came from memory.

**Why it can't simply be bumped:** layout 28 widened zone 1 (500 m to 640 m), so the caves move. The save
keeps its things by position (about 44,500 dug blocks, 26 stations, 121 boxes, 5 build pieces), and on a new
map they would land in rock or mid-air. Claude offered to move the dwarf (backpack, skills, progress) into
a new world. The owner chose to leave it alone.
