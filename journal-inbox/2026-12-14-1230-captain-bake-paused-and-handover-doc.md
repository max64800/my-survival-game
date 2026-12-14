## Dec 14 (midday): Captain "in the game" viewer paused, creature list, handover document for ChatGPT

**What we did.**
- The owner wanted the Captain review page's 3D model to show the real in-game moves (ShieldArm posing), not
  videos ("I cannot pause them, I cannot turn them around"). Claude built most of it: `captaincheck` got a
  `bake=<file.json>` option that listens to the skeleton's `skeleton_updated` signal (Godot still has the
  modifier results in the bone poses at that moment) and writes every bone's position, turn and scale for
  every frame of walk, Shield Charge, Axe Chop, Shield Sweep and rest. The page got an "In the game" button
  row that turns that file into three.js clips. Three bake runs were needed (the first two missed moves:
  the loop was too short, then the rest recording blocked the walk recording). Then the owner said
  "pause, ignore it. ChatGPT is doing it on his own." The work stays **uncommitted** on the PC
  (`src/debug/captaincheck.gd`, `tools/art/f1362_skeleton_page/web/index.html`, `web/.gitignore`, `make_web.sh`).
- A plain bullet list of every creature: animations improved vs. still stock, for the owner to pass on.
- `docs/HANDOVER-2026-12-14-creatures-for-chatgpt.md`: the handover for ChatGPT, who takes over the creature
  work. Rules, toolchain, the three build pipelines, status per creature, the struggles creature by creature,
  what worked and what did not, open work, where things live. On the owner's request it also has the
  new-chat and model-switching rules (section 2b) and the skills, packs and tools we download (section 2c).
  Two Haiku helpers read the journal and feedback files for it.

**Hurdles.**
- A Python edit script failed with a quoting error (`\"` inside a normal string); rewritten with single quotes.
- The Node parse check of the page matched the wrong `<script>` block; used the last one.
- The bake run first recorded only two moves: the robot's loop ended before the Captain walked close enough.
  Loop made longer (45 s), state prints added, walk recording now preempts and retries if too short.
- Lesson again: the page viewer only plays what is baked in the `.glb`; game-code posing is invisible there.
  The owner now expects the page to show the real moves. Whoever finishes it (ChatGPT): see handover 8.3.
