## 2026-12-08: Ember Deep 2nd round, part 2 (Foreman's lava, spike blocks, King's Guards)

**What we did**
- **F1250 slag follows the thrower:** the glowing lump is part of the Slag Thrower's tongs model, so after a throw it
  stayed in his hand and walked along with him. Now the lump in the tongs hides when he throws (the thrown lump flies
  on its own) and comes back glowing at his next wind-up (`Monster.tong_lump`).
- **F1253 lava from nowhere:** the pour used to come out of thin air beside a chain that went up to the ceiling
  (plus 4 more chains stacked on top). Now the chain hangs from the great furnace's hood rail, the metal wells up in
  the furnace's fire pot (a small glowing pool) and spills over its front rim to the floor. Nothing new was modelled:
  the spout and pot spots are numbers in the dungeon plan (`make_emberdeep.py`), read by `MonsterManager._pour_fx`.
- **F1251 dark blobs:** the lava look has "crust islands" (dark cooling slag). They covered about 40% of the floor,
  which is right for an old lava pit but looked like black blobs on fresh metal. Two new settings in the lava shader
  (`crust_cover`, `glow_gain`): the pit keeps its old look, the pour has only a few small crust bits and glows
  brighter. When it cools, the crust now grows over it and the sheet sinks into the floor instead of vanishing.
  A test render (old and new side by side) showed the old look really was mostly black blobs.
- **F1252 the Foreman can't reach you on the blocks:** each of the 4 raised blocks now has a popping spike floor on
  top (Shield Hall's `spike_pop`, made by another chat). Diagonal pairs take turns. From the moment the Foreman starts
  his pour's wind-up until the lava has gone, they stay down. After that they wait for a fresh round, so they always
  rattle as a warning before they slam up. New test `test_the_spike_blocks`.
- **King's Guards:**
  - F1243 + F1236: every guard attack now steps in after you (`step_in`, like the Barrow Keeper). The sword guard's
    hit distance itself stays honest (it only lands where the blade really gets, the F789 rule), but he no longer
    stands still while you back off.
  - F1244: the parry star (every creature) now shows 0.3 s before the blow instead of 0.4 s. A parry only counts in
    the last ~0.15 s and people react in ~0.2 s, so at 0.4 s pressing "on the star" was too early.
  - F1245: the guards' star was always 0.6 m "up" from the hand. With a spear held level, "up" is above his head.
    Now it goes on the weapon's real tip, measured from the weapon (the spear points forward, like the player's).
  - F1242: guards swing with the same code as the player's dwarf, whose whoosh is quiet because it plays right by the
    camera. Guards now get +8 dB.
- F1255 (lantern faces the wall): every wall torch passed the "room in front, rock behind" check and Ember Deep has no
  lamps, so Claude asked the owner which lantern they mean.

**Mistakes and hurdles**
- Another chat (Hammer Works) kept editing `monster_manager.gd`, `monsters.gd` and `mine_traps.gd` while this chat
  worked. Every commit went through a private git index with only this chat's own pieces, then the shared index was
  synced. Once the file changed between the check and the commit, so Claude re-read the committed diff to be sure
  none of the other chat's lines went in.
- FEEDBACK.md had another chat's claim line staged. Claude built its FEEDBACK commit from the last saved version plus
  only its own lines, then re-staged the file so the other chat's line stayed staged for them.
- The first test render failed ("Node not inside tree") because the camera was aimed before it was added to the scene.
- `test_skeleton_miners.test_prop_warden_picks_his_moves` fails (he picks no attack at 2.2 m). This chat didn't
  touch how creatures pick attacks; it most likely comes from the Hammer Works chat's fight changes (6c700ba8).
  `test_kings_captains` failed once, then passed on a rerun (flaky).
- Left for a new chat: F1235 (a dying guard turns into a grey blob), F1237 (hurt animation with no hit), F1255.
