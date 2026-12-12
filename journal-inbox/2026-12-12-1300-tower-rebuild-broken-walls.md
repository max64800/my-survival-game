## Dec 12: Rebuilt ruins no longer keep half-broken walls (F1365)

**What we did:** The owner rebuilt the ruined watchtower and some of the new broken walls (F1229's versions)
stayed half broken. The cause was an old rule from Nov 20: "fixing a ruin with **wood** leaves the worn walls
standing" (back then a worn wall only missed a stone or two, so it looked fine). F1229 gave worn walls 9 much
more broken looks, so after a wood rebuild they stood out as half-broken walls. Stone and brick rebuilds already
replaced them.

The owner's new rule: every broken piece must become whole. Claude took the old "keep worn walls" rule out of
`src/build/builder.gd` completely (the keep lists, `_worn_to_go`, `_plan_keeps_worn`, `_ruin_slot_whole`, the
Twin Gate exception, and the tower/spire "worn_over" height). A new small helper `Builder.ruin_broken()` says
what counts as broken. All ruins (tower, outpost, Brewhall, spire, Twin Gate, kiln) use this same rebuild path,
so they're all fixed. Co-op stays the same: the host takes the broken walls down and tells everyone.

Tests: the tower's wood rebuild test now checks that no broken piece (or broken look) is left and that every
piece of the plan stands whole. The Brewhall, outpost and spire tests used to check "worn walls stay in wood";
they now check that none are left. The 3D preview scripts for the kiln, Brewhall and spire ruins and
RUIN-RULES.md were updated to match.

**Hurdles:**
- A search over the whole folder (including `.godot`) ran past 2 minutes; Claude switched to searching only
  `src` and `tests`.
- One test edit failed because Claude guessed the wrong number of tabs at the start of the lines; it checked the
  real characters and fixed it.
- Running the tower's wood rebuild test on its own hits a graphics error in the test's fake screen (a texture
  failing to load) before any wall check. Run with the whole tower test file, all 6 tests pass.

- The outpost's wood rebuild test then got stuck on "Clearing rock where the next piece goes". Claude first thought
  the test simply ran out of steps; giving it more steps left even more pieces, so that wasn't it. Printing the rock
  at the stuck spot showed the real cause: two back walls stand on a cave bump, and the test world had only loaded
  the ground near the front gate, so the digger was refused ("not editable"). In wood those worn walls used to be
  kept, so nothing ever had to dig there. The test now waits until the ground under the whole outpost is loaded
  (in the real game the ground around you is loaded, so the dig works).
- Several ruin tests also stop on an engine error from the tests' fake graphics ("texture is null") when a rebuild
  starts. It comes from the build site's hidden plan pieces and happens before the wall code runs; it comes and goes
  between runs. It's not part of this fix.

**Not done:** a world where the tower was already rebuilt in wood still has the old half-broken walls standing;
the fix only works for rebuilds from now on.
