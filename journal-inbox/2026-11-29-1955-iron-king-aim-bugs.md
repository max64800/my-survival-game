## Nov 29, 2026 (evening): the Iron King's blows aimed, his feet, his axe, his cape, and the moves page (F981)

**What we did**
- **Aimed every blow.** The floor warning now sits where his weapon really lands. A robot test (`ironhits`) swung all 22 blows at a dummy, and all 22 hit.
- **Feet on the floor.** In the Shield Charge, the Sword Lunge and the Rush, the borrowed animations crouch like a tall human, so the dwarf king sank about 60 cm into the floor. Now the game watches his lowest shin. When it drops below his normal standing height, it lifts his whole body back up.
- **Axe beside his head.** In the Chop, the greataxe handle went up to 28 cm into his head and neck. Now each frame checks how close the handle comes to his head and neck, and tips the axe out around his hand until it clears them (about 2 cm left).
- **Cape smooth in the axe phase** (owner: "it had rough folds"). The cape's top strip copied the bones of the chest plate under it, and those included his arm bones. When he raised the axe, the top corners went up with his arm and the cloth creased hard. Now the cape never follows his arms, and the change from "shoulders" to "back" happens slowly over 18 cm.
- **3D moves page (v2).**
  - The Shield Bash cone opens in front of him, not behind.
  - Every floor shape turns the way the game turns it.
  - The Shield Charge lane is red (red means you can't block it, so roll).
  - The buttons match the new phases: the axe vanish, then sword + rage, the slashes and the lunge.
  - Re-recorded his moves for the page.
- **New robot camera:** `ironback` takes the robot pictures from behind him, to check the cape.

**Mistakes and hurdles (including Claude's own)**
- **A temp file in the wrong place.** For "commit only my files", I first put the temporary git list file in the Windows temp folder. Git couldn't use that path. Fix: keep it inside `.git`.
- **Reading the wrong pose.** I first read his foot bones at the wrong moment and got the "human" pose, before the dwarf shaping. That was about 60 cm off. Fix: read the shin hit bubbles, which are measured after the shaping.
- **Measured his standing height too early.** That made the lift wrong. Fix: the standing height now rises slowly while he is idle.
- **Lifting him in every move.** That moved his weapon, so blows missed. Fix: lift only in the three dash moves.
- **Debug messages caused misses.** Printing a message every frame made the game slow, and slow frames made blows miss. The hit check looks at the weapon once per frame, so a fast swing can skip past you. I removed the prints. The low-FPS miss itself is a "Claude noticed" item waiting for the owner's OK.
- **The first axe dip was too strong**, and a couple of shell commands broke on quoting. Small re-runs fixed them.
- **Forgot the Godot path once.** A run failed because I didn't set the GODOT path first.
- **The browser tool wouldn't connect** to check the page. Fix: took pictures with headless Chrome instead, using the page's `?at=move,time` switch.
- **The new recording had different moves** (sword instead of "Rage Chop/Spin"), so the old buttons pointed at moves that are gone. I made new buttons. My first edit lost one closing tag, which pushed the play controls to the top. I found it in the check picture and fixed it.
- **`git pull` was blocked** by other chats' unsaved work in `FEEDBACK.md` and `src/main.gd`. I didn't stash. I wrote my F981 update into both the working file and the committed version, so their edits were left alone.
