## Nov 29: F751, measuring speed in the finished game (part 1) + shader-hiccup counter

**What we did**
- Made the game into a finished .exe for the first time: export settings (`export_presets.cfg`) and Godot's
  official export templates (a 1.3 GB download, only the Windows parts kept).
- The speed log now counts "shader hiccups": a frame that waits while the graphics card makes a new look.
  Each FPS line says how many, and each slow one gets its own line.
- Ran the speed check in the finished game. It works.

**Mistakes and hurdles**
- First try at the finished game didn't start: "DwarfFace not declared". Another chat added the face code
  5 minutes after we made the .exe. Fixed by making it again.
- An in-editor speed check closed by itself after loading (exit 3, no error); not found why. The finished-game run was fine.
- The numbers were useless: 6 other test games from other chats were open, the graphics card was ~4× slower
  (100 ms a frame instead of ~25). Lesson: speed numbers only on a quiet PC.
- The first hiccup counter called every frame a hiccup on the busy PC (all frames were over 50 ms).
  Fixed: a hiccup must also be twice as slow as the frames around it.
- Found: the finished game is 3.5 GB. Worth checking before Steam.

**Left:** the real measurement on a quiet PC.
