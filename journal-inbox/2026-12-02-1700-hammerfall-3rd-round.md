## Dec 2: Hammerfall 3rd round (fixes from the 2nd play test)

**What we did**
- Gatehouse Tunnel: 3 swinging anvils now swing *across* the tunnel (wall to wall, out of step), so the middle is no longer safe. Each one stays inside the tunnel (F1077, swing part).
- Great Anvil Hall: the two Slag Throwers moved off the giant anvil onto the floor (F1080). Their ember patches now last 2 minutes and are 2 m wide, with at most 14 glowing at once.
- Tipping fire bowls: swing back and stay hot is now the default for every dungeon. It had only been switched on for Emberdeep (F1098).
- Copper scrap icon: ran Godot's import so the game loads the new picture (F1100).
- Stamina (F1103): run dry and you're Exhausted (slow comeback until half full). Every parry costs stamina.
- Shield (F1105): blocked bolts, slag and thrown things do only a tenth of their damage.
- Gearmaster: only one King's Guard now (F1104).
- Gear Walk: one tile wide, with push walls all along its west wall (F1081, layout part).
- Dev dungeons (F1110): you keep all your gear when you die, and killed creatures stay dead.
- Master of the Works (F1112): his rings no longer knock you down; two rings set you burning.
- Smeltwarden (F1109): the ladle puddle sits 8 cm up instead of 2 cm. It isn't checked in the game yet.

**Mistakes and hurdles**
- The first `git pull` failed quietly because of local changes, and then the push was rejected. Fix: committed the local fix first, then merged.
- My feedback numbers clashed with another chat's F1097. Fix: shifted mine to F1098-F1112.
- The merge doubled one line in `SWINGS` (mine_traps.gd), which would break the file. Fix: removed it.
- I wrote the wrong F-number in some code comments (F1102 instead of F1103). Fix: corrected them.
- Narrowing the Gear Walk broke the map builder: it insists doorways are 4 m wide. Fix: a new "narrow" opening type for the walk's two ends.
- The rebuilt map moved a lamp and a Slag Thrower into two decor gears. Fix: nudged them apart.
- A boss test failed because my own change worked: the leap's rings now set the test dwarf burning, so health kept dropping. Fix: the test puts the fire out first.
- Two Hammerfall tests were out of date:
  - The hoist test came from before F1096 (the hoist now goes round by itself).
  - The anvil test still expected the throwers on the anvil.
  Fix: updated both.
- A broad search over the whole repo timed out. Fix: searched narrower.

**Note for other chats (from the open-world chat)**
- While I worked, the open-world chat pulled the Mac's F1097 loading screen into this folder:
  - `hud.gd` now uses LoadingScreen.
  - `game_authority.gd` got its F1116 change.
- It saved my uncommitted lines in `hud.gd` and `game_authority.gd` and put them back. I committed only my own lines.
- F1113-F1127 were added to FEEDBACK by that chat. F1114, F1116, F1117 and F1126 are done.
- `src/player/dwarf.gd` has a `DIGDBG` print that isn't mine. I left it uncommitted.

**Left for other chats**
- Art: the anvil and giant anvil look, gear teeth and stones, the morning star room, the ember spill look, health bars, the King's Guard death, the rings' rise animation, Bone Rot green weapons, the drawbridge spikes.
- Speed: the room-entry freezes and FPS (F1102).
- F1108 (a boulder that didn't hit): Hammerfall has no rolling boulder, so we need to know which room it was.
