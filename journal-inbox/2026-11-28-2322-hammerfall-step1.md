## Nov 28 — Dungeon 11, The Hammerfall Works: step 1 built (F984)

**What we did**
- Built the eleventh dungeon's step 1 from the decisions file: 72 rooms and passages on three levels (the works at 0,
  the gear galleries 10 m up, the undercroft 10 m down), joined by three 5-step brick stairs (Gear Stair up,
  Undercroft Stair and Ore Stair down).
- The way out is a chain hoist (the same lift Emberdeep uses): stand on it, it rises 10 m to a room behind a barred gate
  with a lever.
- Creatures: skeletons (Bone Rots, Hollow Miners, Slag Throwers, Rune Callers, a Forge Guard) up top and in the gear
  galleries, smith ghosts in the undercroft. Three new bosses with borrowed bodies for now: the Gearmaster (carries the
  Gear Key, Rune Elder body), the Smeltwarden (carries the Hammer Key, big Forge Guard body) and the Master of the Works
  (the final boss, Forge Foreman body).
- Old traps reused: bear jaws, the loose stone over a buried chest, a cracked wall to the Oil Vault, a tripwire + rolling
  boulder + spike-hole chest in the Slag Cellar, the Smelter's Hall ambush portcullis, loose bricks over the Ore Stair,
  three crushers standing in for the great press, spikes at the bottom of the Chain Chasm.
- The two-lock gate: each key opens only its own lock; the gate opens when both are open.
- New: a **treasury portcullis that starts shut** and lifts for good when the Master of the Works dies (remembered in the
  save as `dungeon_lifted`). Before this, every portcullis started open and only dropped as an ambush.
- Recipe stand with the Hammerfall scroll (teaches the two-handed Bronze Mace), dev menu button "Dungeon 11".
- New files: `tools/dungeons/make_hammerfall.py`, `blueprints/dungeons/the_hammerfall_works.json`,
  `tests/test_hammerfall.gd` (14 checks, all passed on the first run).

**Mistakes and hurdles**
- My first script to paste the map into `dungeon_map.gd` broke: I wrote it through a shell "heredoc" and the shell
  mangled the `\n` (new line) inside the text that splits the decisions file at its ``` code fence. Fix: build the
  split string from character codes (`chr(96)*3 + chr(10)`) so nothing needs escaping.
- Another shell heredoc full of quote marks stopped with "unexpected EOF". Fix: write the Python helper scripts as files
  in the scratchpad and run them, instead of typing them into the shell.
- The plan's stair floors were the step *tops*; the map needs step *bottoms*, so the gear stair became 0-8 instead of 2-10.
- The Chain Chasm first touched the Pattern Room and didn't reach the bridge's ceiling; moved it to z 20-28 and 16 m tall.
- The molten channel needed a floor 2 m under the undercroft so falling in reads as "deadly", not "a step down".
- Junctions wider than 4 m between rooms at the same height can't take a doorway; they became "open" joins.
