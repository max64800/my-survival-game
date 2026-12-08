## Dec 8: Root Mine fixes (F1200-F1206)

**What the owner said:** after a run through the Root Mine, the owner sent a list. Timber stood in and over the spike pit. The second-floor skeletons woke too early. Some posts didn't touch the catwalks. The dwarf's stun felt bad (frozen, then a late fall). The boss's spin could still be parried. Stunned skeletons only looked dizzy and didn't fall. The boss's charge hit after you had dodged it.

**What we did:**
- **Pit (F1200):** after the mine script builds its towers, it now removes every timber frame and brace over the pit (5 pieces, 16 props). They're removed *after* being built, so the random numbers for the rest of the mine stay the same and nothing else moves.
- **Posts (F1201):** the robot camera showed the Lower Walk and Rockfall Ledge posts standing 20 cm past the boards' edge. They moved under the boards.
- **Spin (F1202):** the Prop Warden's Plank Sweep is now "no parry". A shield still blocks part of it.
- **Charge (F1203):** the charge hit anyone within 3 m of the boss's middle. That made sense when hits were only checked at the end of a run (F671). Now hits are checked every frame, so 1.5 m is enough.
- **Dwarf stun (F1204, came back from F663):** the real cause was the fall starting and the normal "ouch" flinch replacing it in the same moment. The dwarf stood frozen, and then the "get up" move played from a fall that never showed. Now no flinch can replace a fall.
- **Skeletons (F1205, came back from F625):** F594 step 2 had made skeletons stand dizzy. They fall apart again and stand up when the stun ends. The owner's newest wish wins.
- **Waking early (F1206, came back from F668):** the floor-2 skeletons could notice you from the cave floor through the deck, because this mine lets sleepers notice you from other rooms. Now a sleeper ignores anyone more than 2.5 m above or below it in another room.
- New check: `test_prop_warden_spin_cant_be_parried_and_his_charge_is_short`. The skeleton stun test now checks for the fall.

**Mistakes and hurdles:**
- F1198 and F1199 were already taken by another chat's unsaved work, so we used F1200 and up.
- A find-and-replace on the boss's attacks stopped with an error, because the Brassgate boss has the exact same Shield Charge line. We changed only the Prop Warden's lines, by line number.
- When the skeleton test was rewritten, the search for the end of the test matched too early and left old lines behind. We deleted those lines by hand.
- The new skeleton test first expected dizzy stars over the fallen skeleton. The game hides stars while a creature lies on the floor (they'd float over empty air). The test was wrong, not the game.
- `monster.gd`, `monster_manager.gd` and `test_monsters.gd` also held another chat's unsaved changes, so only our own lines were committed.
- Other bosses (like Brassgate's) still have the 3 m charge reach. We asked the owner before changing them.
