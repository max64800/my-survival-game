# Iron King: new phases, the sword, and real weapon hits (F981)

**What the owner asked (looking at the 3D moves page, Nov 29):**
- Three phases: hammer + shield, then at 75% he melts into ghost bubbles and comes back with the greataxe, then at 25% the same again, back with a big one-handed sword and ghost rage.
- The sword: a 2-hit side-slash combo and a stepping lunge. Faster than the Shield Bash, slower than your dwarf.
- Hammer Slam: one floor circle only. Red floor marks = you can't block it.
- Every blow must hit with his REAL weapon, not the floor shape.
- Bigger axe (2x), bigger hammer with a longer handle below the hand. Plus some bugs (Bash cone behind him, sinking in the Charge, axe through his neck, cape breaking).

## What we did
- **Brain (`iron_king_brain.gd`):** three phases (GUARD, AXE, RAGE). A phase change is now a "phase" order with a spot `to`, 6 m from you, facing you. Each move says what it holds (`arms`) and which part of him hurts (`hurts`: weapon, shield, body). New moves `slash` (2 in a row) and `lunge` (steps 2.2 m). `unblockable()` makes the Shield Charge's mark red. The shield smash and the Slam's wave ring are gone.
- **Hit test (`hit_shapes.gd`):** new `touch()` / `touches()`. They check if his weapon box touches a player's hurt bubbles (box against capsule, capsule against capsule). New test: a box touching a body counts, 10 cm away doesn't.
- **The King (`iron_king.gd`):** `arm("sword")`. His hit boxes are measured again on HIS weapons after they're swapped in. A new AGAIN stage handles the combo's second slash. The lunge and the charge both run forward. While a blow swings, he checks every computer's player against his weapon and sends `hit(order, who)` once per swing. The phase change is the ghost-bubble vanish, then he gathers again at `to`. The broken-shield code and its shader are deleted.
- **Floor marks:** red for blows you can't block, the wave ring removed.
- **Models (`iron_king_weapons.py`):** axe 2.5x the old build (2x the old size), hammer 1.2x with the haft 50 cm past the hand, a new chunky iron sword (`ironking_sword`).
- **Robot check `ironhits`:** you stand still in front of him for one round. It prints HIT / Missed and DEBUG_REACH (how far each weapon really travels).

## Mistakes and hurdles
- My edit script tried to delete the broken-shield code twice. An earlier cut had already removed it, so the script stopped. Nothing was written. I fixed the script and ran it again.
- The new hit box would have been measured while he was invisible (during the vanish). That measures nothing, because it only counts meshes you can see. Fix: give him the new weapon after he reappears.
- **The big one:** after the change, the shield and hammer hit fine, but the axe and sword almost never did. I measured it: the Chop lands about 1.5 m to his RIGHT, and the sword swings out to his side. The floor warnings sit straight ahead (and the Chop's said 4.6 m when the axe only reached ~1.2 m before it grew). Still to do: turn him so the real blow lands on you, and draw each mark where the weapon really goes.
- I used `git rm --cached` on the deleted shader. That touches the shared index, which is risky with other chats working in the same folder. It was only my own file.
