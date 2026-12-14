# Dwarves Never Fall • project guide

Start with AGENTS.md. Use this page as an index. On 14 December 2026 the project had 272 GDScript files under src and 222 test files. Follow the current code when a note is stale.

## Where to look

| Task | First stop |
| --- | --- |
| Approved scope and pacing | docs/superpowers/specs/2026-11-14-dwarf-survival-game-design.md, docs/design/README.md and zone1-progression.md |
| Startup, menus, saves | project.godot, src/main.gd, src/ui, src/save_game.gd |
| Steam and direct co-op | src/net/session.gd, game_authority.gd, src/debug/netcheck.gd |
| Cave generation and digging | src/world/cave_maker.gd, cave_generator.gd, world.gd, mat.gd and addons/zylann.voxel |
| Building and ruins | src/build, blueprints, docs/design/RUIN-RULES.md |
| Movement, combat, enemies | src/player, src/combat, docs/design/combat-and-monsters.md |
| Crafting, survival, progression | src/items, src/survival, src/progress, docs/design/progression-and-economy.md |
| Graphics, models and sound | src/art, tools/art, tools/asset_forge, assets, src/music.gd, src/sfx.gd and CREDITS.md |
| Tests and game captures | tests/run_tests.gd, src/debug, docs/CLAUDE-REFERENCE.md |
| Video work | video/editor/motion and existing project Remotion skills |

## Current handoff

- Claude's [creature handover](HANDOVER-2026-12-14-creatures-for-chatgpt.md) is about creatures. Read sections 7–9 for lessons, pending work and paths. Check git history before repeating work. Commit a5beb302 already covers Captain preview changes described as pending there.
- F1362 is pending owner review. Check the Vault Captain in game before advancing through the other skeletons one by one. Keep owner decisions on the two optional moves open.
- Player work is separate. Start with Dwarf Weapons.html and tools/dwarf_viewer/README.md. Check src/player/dwarf_rig.gd, dwarf_fist.gd and dwarf_one_swing.gd. Rebuild with tools/asset_forge/dwarf_anim_export.gd. The previous pass recorded 84 clips. Spear wrist rotation at the start of the thrust still merits visual review. The latest animation edits and local viewers may be uncommitted.

## Local workflow

Run from the project root. The helper respects GODOT and BLENDER if configured. Otherwise it checks the standard Windows installs and PATH. It changes no global settings.

~~~text
python tools/codex_start.py --map
rg -n "func_name" docs/CODE-MAP.md
python tools/codex_start.py --test only=dwarf_fist fn=sword_run_to_walk
python tools/codex_start.py --test
python tools/codex_start.py --test full=1
~~~

The last two are quick and full runs respectively. Choose the appropriate scope. Test wrappers import the project first. The code map can show up as a generated diff. Keep unrelated changes separate.

## Skills and references

Four project-local [GodotPrompter skills](https://github.com/jame581/GodotPrompter/tree/27fb5b28aadc795f4bc5a1aac2c20ee5406c24ee/skills) under .agents/skills provide optional reference material. The MIT license is beside them. Use animation-system, multiplayer-sync, godot-debugging or godot-optimization only when relevant. Keep the existing game architecture and test runner. Avoid loading the entire collection.

See the [Godot 4.7 manual](https://docs.godotengine.org/en/4.7/), [official demo projects](https://github.com/godotengine/godot-demo-projects), [Codex project instructions](https://developers.openai.com/codex/guides/agents-md/) and [model picker guidance](https://learn.chatgpt.com/docs/models). Check the engine version before borrowing an example.
