## Dec 9: Soot Moth flies like a moth (F1305)

**Owner:** asked if it moves like the bat; chose "add moth flutter" (keep the bat's circling and turn-taking dives).

**What we did**
- `MonsterModel._moth_flutter`: the moth's picture jitters in zig-zags (side to side, dips and lifts, a wobbling roll),
  made of sines at odd speeds so it looks random but is the same for every player. Only the model moves, not the
  monster's real spot or hit box, so co-op and hits don't change. It calms down in the dive warning (taking aim).
- The model gets a "flutter" flag when it has moth antennae. Test `test_it_flutters_in_zig_zags_like_a_moth`.
- The 3D page's Fluttering pose shows it too.

**Hurdles**
- `test_bats_wake_to_light_and_stay_until_you_leave` fails, but it failed before this change too (other chats' unsaved
  monster edits); the flutter only runs for models with moth antennae.
