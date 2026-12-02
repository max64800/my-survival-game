## Dec 2 — The Hammerfall Works, 1st round feedback (part 1)

The owner played dungeon 11 as the 4th dwarf and sent 22 notes (F1075-F1096). This chat did the dungeon-plan part. The rest is handed to a new chat.

**What we did**
- **Bigger skeleton packs (F1076):** a new `pack()` helper in `make_hammerfall.py` places 8-9 Bone Rots in rings. It keeps them inside the room and away from traps. Six rooms now hold a pack.
- **Fewer ghosts (F1085):** the Furnace Undercroft went from 3 ghosts to 2.
- **Guards for the bosses (F1083, F1094):** 2 King's Guards stand with the Gearmaster, and 2 more in the Master's hall.
- **Anvils not in a line (F1077):** a new model, `trap_swing_anvil_side`, hangs the anvil 1 m to one side of its girder. The 4 anvils now go left, right, left, right, so you can't just walk past along one wall.
- **Axe blade edge first (F1092):** the blade plate was lying across the swing, so its flat face hit you. We turned it 90° in the Blender script. Its hit test is now a ball round the blade's middle.
- **Spikes in the molten channel (F1086).**
- Tests: all 35 Hammerfall checks pass.

**Mistakes and hurdles**
- A Python edit script had a `\\` inside a heredoc. It crashed before changing anything. Switched to the Edit tool.
- In the Blender script, `meshes()` gives back names, not objects, so `.matrix_world` crashed. Fixed by looking each name up in `bpy.data.objects`.
- The render step made no picture we could find, so the new anvil and blade haven't been checked by eye yet. The owner's play test will show them.
- **Shared staging area:** another chat had its own files staged when it was time to commit. Committing normally would have swept their work into this commit. Fix: commit through a private index (`GIT_INDEX_FILE`), then put this chat's lines back into the shared index so their next commit won't undo them.

**Left for the next chat**
- F1086: why nobody noticed you in the Molten Hall (the room lookup looked right), and ghosts crossing the pit.
- F1088 (the empty space behind the boulder, slag_nook), F1089 (dart trap plate), F1095 (the lantern), F1096 (the lift going up and down).
- Bosses: F1083, F1090, F1091, F1094.
- Tuning: F1078, F1084, F1087, F1093.
- Models: F1075, F1077 look, F1079, F1081, F1082.
