## Dec 1: Cave walk, the full test run (follow-up)

- With the owner's OK, two other chats' full test runs (started 3:03 and 3:04 PM, stuck for 4 hours) were closed,
  then the full run (`full=1`) went alone. It still hit its 2-hour limit at the `test_glow_*` tests: a full run
  now takes well over 2 hours. Next time: start it with no time limit, or split it.
- Failures it found, none from the cave walk (the walker only runs in layout 21):
  - `test_dungeon.test_the_door_frame_covers_its_hole` (seed 7): that test builds a **layout 14** cave; in layout 21
    the rock over Mossgate's door is fine (checked).
  - `test_dungeon_places.test_all_twelve_in_their_rings` (seed 42): `DungeonPlaces` is an old picker the game no
    longer uses (dungeons come from `DungeonMap.find_spot`); it re-picks on the finished cave, where mineshafts now
    take some of the solid rock.
  - Other chats' areas: sword digs (`test_needs_pickaxe_selected`, old), `craft_2.ogg` deleted in the working copy,
    `test_no_free_shield`, camera / aim / lantern (`material` is null), fist swings, Ember sword burning, ghost mace.
