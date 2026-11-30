## Nov 30 — The King's Guard, round 5 (F985)

**What we did**
- **Hands behind the body (guards 3 and 4):** the owner said "we already have this animation on the playable dwarf,
  just copy it". We measured where the hands go, on a guard and on a bare dwarf doing the player's moves.
  - Guard 3 (two-handed axe) had his own stance, an extra side swing and 6 cm of extra handle room. Those lifted his
    hands to his shoulders and up to 27 cm behind his chest. Now he only uses the player's great-axe moves: the
    ready hold, the chop, and the spin for the heavy. His hands stay in front.
  - Guard 4 (spear) already used the player's moves. The real problem was his spear model: its "hold here" point was
    in the middle of the whole outline. The one-sided spear head pulled that point sideways, so the shaft sat 6 cm
    beside his palm (the axe was 10 cm off). The weapon script now puts the hold point on the handle for the
    one-sided heads (`HANDLE_AT_ORIGIN` in `kings_guard_weapons.py`). That also fixes the spear floating in front of him
    when he runs.
- **Guard 1's shield:** it tipped round its bottom rim and was pushed 3 cm out, so the part his hand holds stood 27 cm
  from his hand (the player's shield: 6 cm). Now it tips a little round the spot his hand holds (`SHIELD_PIVOT`),
  so it lies along his forearm. It is now about 10 cm off his hand, lying flat against his arm.
- **Guard 2:** a short 0.35 s pause after hit 1 of his combo, so hit 2 starts from his ready pose instead of passing
  his sword through his own head. His neck: see the mistakes below.
- **Capes on guards 3 and 4:** the cape followed the leg and arm bones, so it stuck to guard 4's right leg and stuck
  out at guard 3's shoulder. A new step, `cape_free` in `kings_guard.py`, moves the cape's leg and arm pull onto his
  hips and collarbones, so it hangs from his shoulders and swings with his body.
- Page republished with all four guards.

**Mistakes and hurdles**
- **Guard 2's neck fix in round 4 did nothing.** It thinned the points that follow his neck bones. But the pale lump
  under his jaw is the top of the dwarf's *torso* piece, which follows only his chest. Zero points were moved. I found
  it by hiding his skull on the page, then hiding each piece one at a time and checking one pixel under his jaw:
  only hiding the torso made it go dark. Fix: a new `_thin_neck` finds the neck stub by height (the top 8% of
  the torso, middle part only) and squeezes and darkens it. Lesson: before thinning "the neck", check that the lump is
  really tied to those bones.
- **Weapon models off-centre:** the model saver puts the hold point in the middle of the outline. That is fine for
  a sword, but wrong for an axe or spear with the head on one side. It looked like "hands behind the body" until I
  measured palm-to-shaft distances.
- **Shield maths:** turning something "round its own point" means moving it there, turning, then moving back.
  Round 4 turned round the bottom rim, which swung the held part far off his hand.
- A Python text-replace wrote `\\` plus a newline and glued two code lines together. Fixed by hand with the editor.
- My page helpers live in the page's own script, so after a reload they must be added again. A trick to grab the
  3D scene from outside failed, because the page's script names (`scene`, `shown`) are reachable directly.
- Local main has split from GitHub, so a plain `git diff` showed my files as "all deleted". I compared against
  GitHub's copies directly instead, and committed through a private index (only my own files).
