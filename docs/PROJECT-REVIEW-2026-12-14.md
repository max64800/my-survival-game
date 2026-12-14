# Dwarves Never Fall • December 14 project review

**7/10 as a game in development. 6/10 for a public demo. 5/10 for a full commercial release.** These are judgments about readiness for different audiences. They are not completion percentages or averages of file counts.

The strongest idea is coming home to a place you rescued. Dig through a wall, find someone else's ruined tower, patch it with timber, then use the new home to prepare for the next descent. That sells being a dwarf better than the number of items in a menu. I'd show the broken tower, one repair and the first light inside it early enough for a new player to discover this without a guide.

The biggest risk is that the player cannot tell why something happened. A missed swing, an obscured doorway and a weak impact sound can make a fair fight feel unfair. The demo should prove that the player can read the cave and the enemy before adding more content.

## How to read the ratings

5 means there is something substantial to try, with important gaps. 7 means a coherent experience with visible rough edges. 8 is worth showing with focused polish. 9 requires repeated positive play tests. 10 would mean I could confidently ship that part. Half points express a close judgment.

This is a review of the local project, the [creature handover](HANDOVER-2026-12-14-creatures-for-chatgpt.md), recent changes, design notes, owner feedback, automated checks and the prior animation previews. I did not play through all twelve dungeons, listen to every sound, launch historical binaries, or complete a four-person Steam session. Dungeon and version scores are provisional. A pending report is a reason to check, not proof that the defect remains.

## First priority after testing

**The first home costs too much on seed 42.** Both the broad run and an isolated [tower test](../tests/test_tower_rebuild_play.gd#L61) measured 136 planks and 12 ropes. The agreed ceiling is 85 planks. That is 51 planks over budget, or 60%. Earlier owner play put the entire first cave at roughly 100–120 planks. I did not remeasure today's supply. This deserves attention before another enemy redesign.

Keep F1365's promise that every broken wall gets repaired. Compare which pieces now enter the plan and how [the cost is calculated](../src/build/builder.gd#L1303). Try reusing the tower's existing timber or a starter-specific allowance before reducing every ruin's price. Recheck seeds 42, 7 and 1. The player should be able to finish the home with supplies left for basic crafting. Verify that it stays whole after reloading.

**Test evidence.** I stopped the default suite after an hour. The wrapper buffers output and hid 486 lines, so there is no trustworthy total or pass rate. Other work changed files during the run. The visible failures included root tree availability and tunnel roughness. Treat those as leads. With normal file access, seven settings checks, one old-save check, five demo checks and one camera check passed in isolation. The initial run reported file permission errors and a missing material. Investigate the material warning separately if it recurs. The tower price failure reproduced independently. The headless tower run also spent 40.3 seconds in the tower reservation step. This is a profiling lead, not a measured retail load time.

## Versions and milestones

I found no numbered Git release tags. These are the identifiable versions and the seven [roadmap stages](superpowers/specs/2026-11-14-dwarf-survival-game-design.md). The stages overlap.

| Version or stage | /10 | My assessment |
|---|---:|---|
| Older 500 m layout 20 | 6 | A useful compact baseline, designed around seven dungeons. Keep it for old-save checks. |
| Layout 27 | 6.5 | Keeping new worlds in Zone 1 made sense. It stopped unfinished Zone 2 from interfering with the first game. |
| Layout 28, 640 m | 7.5 | Room for twelve dungeons and twelve ruins. The cost is longer planning and more distance between discoveries. Compare travel time and shrine counts on several seeds. |
| December 7 Windows demo | 6 | Smart boundary at three dungeons. The local export predates the latest camera, encounter and animation changes. Retire it as a review reference after a fresh export passes. |
| December 7 Windows full build | 5 | Useful development build. Late encounters, performance and content coverage still need proof. The executable date alone cannot identify its exact source revision. |
| December 14 working copy | 7 | Strongest iteration for creature identity and review tools. Some changes exist only in this workspace. Record a reproducible candidate before comparing builds. |
| 1 · First Tunnel | 8 | Digging anywhere, darkness, lantern and shelter fit together. Test whether a stranger spots loose materials and finds a sensible direction without being coached. |
| 2 · Friends | 6.5 | Shared world changes go through the host. There are join and rejoin checks. Verify a full party on Steam, including two players arriving mid-fight. |
| 3 · Survive & Grow | 7.5 | Food, crafting, hunger, skills and rune discoveries give reasons to explore. Delay explanations until a choice matters. |
| 4 · Build | 8.5 | The rebuilding chest, blueprints and structural support are a distinctive combination. Give the first repaired room an obvious practical benefit. |
| 5 · Fight | 7 | Distinct combos and defenses are promising. Match the visible movement, impact sound and moment damage happens. |
| 6 · Deeper | 6 | A real King's quest and late-game fights exist. The second region is deliberately off. Finish the first region before expanding. |
| 7 · Steam Ready | 5 | Separate demo saves and export settings are a good start. Verify clean installation, gamepad coverage, performance, demo endings and real Steam invitations. |

## Systems I would keep and improve

| Area | /10 | Next improvement |
|---|---:|---|
| Identity and fantasy | 9 | Make restoring an abandoned kingdom the promise of the opening minutes. |
| Terrain and digging | 8 | Preserve free digging. Compare the cost of digging around a dungeon with the reward for going through it. |
| Navigation and map | 6.5 | After a player leaves a tunnel, ask them to point home without opening the map. Reinforce confusing junctions with recognizable landmarks. |
| Building and ruins today | 6.5 | The idea scores 8.5. The opening price fails F557. Keep the repaired walls whole while bringing the starter cost back into budget. |
| Survival | 7 | Check whether a trip ends because of a meaningful supply choice or repeated meter maintenance. |
| Crafting and loot | 7.5 | The fixed bronze recipes give dungeons purpose. Tell players what a new recipe enables and where to use it. |
| Skills and progression | 7 | Fourteen use-based skills plus individual levels, perks and runes need a clear first meaningful choice. |
| Story and direction | 7.5 | The Lost King ties discoveries together. Connect an early clue to the tower and a later dungeon, then test recall. |
| Camera and movement | 6.5 | Retest tight stairs and shots with a wall behind the dwarf, F1370 and F1376. Both fixes are recorded as built. |
| Combat feedback | 6.5 | Review normal hits, blocks, parries and misses with sound on and off. Check F1340, F1342 and F1373. |
| Player animation | 7 | Two-handed carries and complete combos are useful progress. Check the spear wrist, armored dwarf and abrupt changes of direction in game. |
| Creature art | 8.5 | Strong silhouettes and worn, carved details. Keep the accepted models. Improve the remaining stock bodies one at a time. |
| Enemy behavior and encounters | 7 | Make each threat identifiable before it lands. Test the same encounter solo and with friends. |
| Music design | 7 | Separate exploration, combat and boss cues are sensible. Listen for rapid switching when enemies move in and out of range. |
| Sound effects | 6 | Ghost hits, the parry and the Pit Boss spin need distinct sounds. Let a player identify the outcome with eyes closed. |
| Interface and accessibility | 6.5 | Check stamina warnings, status badges and recipe text at small window sizes. Verify controller-only navigation before promising it. |
| Saves and recovery | 8 | Version guards, temporary writes and three backups are good foundations. Restore a damaged test save with two friends' progress present. |
| Loading and frame rate | 6 | Prior recordings show real gains. Measure first launch and the slowest fight again on an exported build, including slow frames. |
| Code organization | 6.5 | Clear folders, but the central multiplayer and cave scripts each handle many responsibilities. Extract one unit when touching it, with tests. Avoid a rewrite. |
| Test and review tooling | 8 | Extensive tests, game robots and rotatable viewers. Add a short release check that always runs the critical path and identifies skipped checks. |
| Project tracking | 6 | Separate waiting for play test, unstarted, optional idea and confirmed failure. F988's title still says unstarted despite a working Foundry implementation. |

## Twelve dungeons

These are review priorities based on [the dungeon catalog](../src/world/dungeon_list.gd), encounter scripts, tests, feedback and design notes. Confidence is lowest for rooms without recent owner feedback.

| Dungeon | /10 | What I'd check next |
|---|---:|---|
| Moss Gate | 7.5 | The first pack, loot door and bronze reward should teach the loop. Repeat the old loot-door crash case on today's build. |
| Lamp Tunnel | 7 | Make the rail turn readable. Verify the relocated minecart leaves a clear exit after the boss, F1345. |
| Pell's Dig | 7.5 | The rebuilt Pit Boss is a good demo finale. Verify his first spin, warning sound and the end screen. |
| Root Mine | 6.5 | Confirm the Prop Warden's shield visually agrees with which side is safe to attack from. |
| Hald's Tomb | 7 | The oath bridge works only if the player can spot the bad slabs. Retest F1351 and ghost reach F1349. |
| Quiet Graves | 6 | Strong theme. Wall fading, ghost reactions and contact sound combine in one place. Best room for checking combat clarity. |
| Brass Vault | 8 | The vault-door shield explains the Captain's rule. Check that an observer can see the rear opening throughout the turn. |
| Shield Hall | 7 | Halfhelm needs a different rhythm from the Captain. Test whether the player can explain both rules after one encounter. |
| Orrin's Watch | 7 | Rune enemies can make this memorable. Check falling-floor readability and whether warnings remain visible in a group. |
| Ember Deep | 6.5 | Give the ranged enemies a distinctive anticipation pose that reads against forge light. |
| Hammer Works | 6 | Excellent opportunity for moving machinery. Recheck rolling gear and fan timings before polishing decor. |
| Cinder Foundry | 7 | Strong goal and boss identity. Verify King foot contact, armor intersections and frame pacing with all enemies present. |

## Character versions

Earlier scores reconstruct the feedback in sections 5–8 of the handover. I haven't rerendered each historical file.

| Character or version | /10 | Verdict |
|---|---:|---|
| Original stock skeleton motion | 5 | Functional starting point. Shared timing makes different jobs feel alike. |
| Lost Miner early rounds → round 10 | 4 → 8.5 | A readable diagonal chop and an aged silhouette make him a template worth keeping. |
| Tunnel Rat round 1 → round 3 | 5 → 8 | The broad follow-through sells the motion. Keep the recovery in every review. |
| Foreman early → round 5 | 5 → 8 | The second hand finally follows the moving grip. His fight still needs the parry check. |
| Vault Captain first armor pass → current | 6 → 8 | The silhouette and continuous guard now tell the same story. Keep the guard during recovery as requested. |
| Player dwarf before → latest local pass | 5 → 7 | Better neck, two-handed carry and combo continuity. One wrist still reaches the limit. Test with equipped armor. |
| Forge Golem | 8.5 | Distinct stone construction and weight. Retest close-contact strikes and death separately from art approval. |
| Chain Warden | 8 | The moving chain is an excellent warning cue. Check that it remains visible in a group and spawns smoothly. |
| Cave Bat and Soot Moth | 8 each | Distinct forms, similar dashes. Preserve a clear difference in color, sound and anticipation. |
| Rock Beetles and Rock Snail | 8 each | Mandibles and turning behavior show intent. Confirm players understand the red charge. |
| Cave Spider | 6.5 | The raised front legs are promising. Give its walk a different rhythm from the beetle if they read alike. |
| Halfhelm | 7.5 | Own fight already. Keep his defensive openings visibly different from the Captain's. |
| Hald and Tomb Shade | 7.5 | The paired attack stands out. Check that both threats remain readable in tight passages. |
| Other ghosts | 6 | Borrowed dwarf swings and soft reactions reduce their identity. Start with one distinctive reaction before rebuilding the set. |
| Iron King | 7 | Strong presence, but a final boss needs convincing ground contact and hands clear of armor. |
| Remaining skeletons | 5.5 | Keep their existing gameplay. Prioritize enemies seen early or repeatedly. Follow the owner's one-at-a-time approval rule. |

## Findings that changed my priorities

- **The demo data file is 97% of the size of the full one.** The December 7 Windows packages measured 4,186 MiB for the demo and 4,335 MiB for the full build. Both presets in [export_presets.cfg](../export_presets.cfg) include all resources with exclusions. This is disk size, not Steam download size. Compare an export inventory with what the three open dungeons load. Keep shared dependencies and test every new exclusion. Both version fields are blank, so record a build ID and source revision too.
- **The previous performance work was effective.** For seed 42 the December 12 journal reports a fall from 455 to 121 milliseconds on entering the King's hall, and from 207 to 52 milliseconds for the slowest fight frame. Loading gained about 3.5 seconds. F1320 still records 44–51 FPS in that fight. These are earlier measurements. I would first measure whether another preload helps enough to justify a longer wait.
- **The demo has two very different endings.** [DemoEnd](../src/net/demo_end.gd) lets the group keep playing after winning and sends them to the menu after a timeout. [The dedicated demo tests](../tests/test_demo.gd) check the app, preset, dungeon seals, save folder and clock math. Add an end-to-end check for both outcomes, including a late join. Test the last-second boss win explicitly.
- **The home already has a benefit.** [Comfort](../src/survival/comfort.gd) rewards a furnished rest. Make that change obvious after the first repair. See whether players choose to return without being told to.
- **The Captain's guard is intentional.** [MonsterManager](../src/combat/monster_manager.gd) checks the moving shield direction. The earlier suggestion to drop the shield after each attack conflicts with the owner's rear-only rule. Keep the guard and test the exposed direction with two players. Review the sweep pose separately.
- **Test results need context.** The local [test runner](../tests/run_tests.gd) skips tests that previously took at least ten seconds in quick mode. The same command can cover different checks on two machines. Keep a fixed, short demo list in addition to the general suite.

## What I would do in order

1. **Restore the first-home budget, then make a trustworthy demo build.** Identify the source revision and local changes. Export both variants. Start from clean test profiles. Confirm the right Steam identity, isolated saves and correct dungeon locks. Recheck the historical Moss Gate crash.
2. **Watch three new players without helping.** Record time to first tool, first repair, first dungeon and first moment of confusion. My target is two of three finding a reason to return home within 15 minutes. Adjust the world clues before adding tutorial text.
3. **Finish the three demo dungeons as one journey.** Test solo and co-op. Beat Pell's Dig before expiry, then test a separate world reaching 90 minutes. Save, reload and rejoin in each case. Confirm the correct ending for every player.
4. **Measure the worst moments.** Compare fresh and repeated loading, rebuilding, large fights and joining a friend. Record the slowest frames alongside average FPS. Use the same seed, machine, resolution and export for each comparison.
5. **Polish in encounter order.** Retest the dwarf and Captain, then one remaining skeleton at a time. For the Captain keep the rear opening throughout the sweep. Finish one ghost impact and one clear parry cue before making more visual variants.

The most useful next deliverable is a short list of things that stopped someone enjoying the first session. Delay the second region, more movement abilities, another crafting tier and a wholesale rewrite until that list is small.
