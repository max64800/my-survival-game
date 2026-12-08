## Dec 8: Lamp Tunnel boss room, the king's page moves to the Recipe Stand, the boss bar sliver (for real this time)

**What the owner asked:** in the Lamp Tunnel (Lampwick Drift) the Pit Boss should break the broken barrel and wood
pile; a stray little wall in the arena corner should go; only 2 skeletons with the boss; his health bar left a sliver
after the kill (also in the third dungeon); the king's page should come from the "lantern" (the recipe stand), which
said "Chest"/"Box" and had 4 slots; the page goes to the journal, not the bag; the page scrolled in like a
teleprompter and only J closed it.

**What we did**
- F1041 (4th time): the play log showed the real cause. `BossBar._still_on(o: Monster)` had a typed parameter; once
  the boss's body was freed, Godot refused the call with a script error every frame (14,174 of them) and the bar froze
  with its sliver. It now takes any object and checks `is_instance_valid` first. This fixes every boss, so it covers the
  third dungeon too. The earlier three fixes treated the symptom (wiping the health on death) and never saw the crash.
- F1194: barrel_smashed and timber_stack join DungeonBuild.SMASH. The broken lamp rack in the office's corner is gone
  (my best guess at "the small wall" from the screenshot; asked the owner to check).
- F1195: one of the 3 Lost Miners in the office removed.
- F1196: recipe stands have 2 slots and accept nothing. When the boss falls, the page goes into his dungeon's stand
  (`GameAuthority._page_to_stand`; with no stand it falls back to his stone body). Taking or right-clicking it from the
  stand goes through `Storage._take_page` → the journal. The panel and hint say "Recipe Stand".
- F1197: the scroll opens already written (a quick 0.35 s glow) and one Esc or E closes it.
- Tests: freed boss in test_the_boss_bar_follows_its_boss, test_the_page_waits_in_the_recipe_stand, Lampwick: 2 guards,
  no rack, both props smashable.

**Mistakes and hurdles**
- I re-ran make_lampwick.py to rebuild the plan. That undid hand edits in the JSON (the name "Lamp Tunnel", the junk
  layout). Reverted it and edited the JSON directly with a small script that keeps its line endings.
- F-number clash: another chat took F1195 at the same moment. We messaged each other and they moved to F1198/F1199.
- A Python replace in scroll_reveal.gd failed on tabs vs spaces; redone with the right indentation.
- A test failed to compile: `var guards := plan.creatures.filter(...)` can't guess its type; it needed `: Array`.
- game_authority.gd also had the other chat's unsaved equip changes, so I staged only my own hunks with a patch.
