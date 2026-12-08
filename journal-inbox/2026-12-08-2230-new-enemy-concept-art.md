## 2026-12-08 22:30: Concept art for the 3 new enemies (F1305)

**What we did**
- The owner picked 3 of the 6 enemy ideas for the last dungeons: the **Forge Golem**, the **Soot Moth** and the **Chain Warden**.
  They said no to the Hollow Guard, and no to the Cinder Shade because it is too much like our ghost.
- Claude made one ChatGPT concept sheet for each (front, side and back views, plus 2 action poses that show the
  "moment to hit it"), in the same painted style as our cave bat sheet:
  - Golem: a 3x-dwarf stone-and-iron giant with a furnace chest. After a slam its chest grate opens and shows a blue core.
  - Moth: a dog-sized forge moth with glowing eye-spot wings. It dives at you and bursts into ash when hit.
  - Warden: a thin undead dwarf overseer (no bulky armour) who throws a chain hook and stumbles when the pull misses.
- Saved in `assets/concepts/creatures/new_enemies/`, logged in CREDITS.md, F1305 updated with the picks.

**Hurdles**
- ChatGPT's message box is not a `#prompt-textarea` any more, so the old way of typing into it failed.
  Fix: type into the focused `.ProseMirror` box instead.
- The "wait for the picture" check looked for pictures named exactly "Generated image", but ChatGPT now names them
  "Generated image 1". The wait timed out even though the moth was finished. Fix: match names that *start* with "Generated image".
