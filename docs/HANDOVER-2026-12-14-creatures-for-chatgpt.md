# Creature models and animations: handover (December 14, 2026)

Written for the engineer (ChatGPT) taking over the creature model and animation work from Claude.
It says what exists, how it is built, what went wrong along the way, what the owner likes and rejects,
and what is still open. Everything here comes from the repo, the journal (`JOURNAL.md`) and the feedback
lists (`FEEDBACK.md`, `FEEDBACK-done.md`). When this document and the code disagree, the code wins.

---

## 1. The game and the owner in one minute

- **The game:** an underground dwarf survival game, 3D, up to 4-player Steam co-op, Godot 4.7.2, GDScript.
  Zone 1 is a big cave with 12 dungeons; each dungeon has its own creatures and a boss.
- **The owner does not code.** Explain everything simply and shortly. They judge by looking: in the game,
  on a 3D review page, or on screenshots they draw on. They give feedback in rounds and expect one round
  per message. Their words are the truth; a check that says "0.00 m off" means nothing if they see it wrong.
- **Two standing rules from the owner:**
  1. Journal every session: your own file in `journal-inbox/<YYYY-MM-DD-HHMM>-<topic>.md` (what was done,
     every mistake and how it was fixed), then `python3 tools/journal/merge_inbox.py`. Never edit `JOURNAL.md`.
  2. 5th-grade explanations.
- **Feedback bookkeeping:** every complaint gets an F-number in `FEEDBACK.md`. Grep both feedback files by
  keyword before adding one. When fixed: cross it out with the date and move it to `FEEDBACK-done.md`.
  Several assistants work in this folder at once: `git pull` first, claim an item with a
  `🛠 in progress (<topic>, <date>)` line, commit that line right away.
- **The repo is public.** Never commit personal paths, user names, keys or Steam credentials.

## 2. The hard rules for every model

Full text: `docs/art/MODEL-RULES.md` (rules 1 to 6, each with an automatic check) and
`docs/art/CREATURE-STYLE.md`. In short:

1. **No Play-Doh.** Every model is built in Blender **by a script** in `tools/asset_forge/builds/`:
   hand-built from the shared kit, or a free CC0 pack model reshaped and repainted. Picture-to-3D tools
   (TRELLIS, TripoSR) are never the final model (two allowed exceptions, both old: the fountain and the
   bronze helm). A test fails if a `.glb` in `assets/models/` has no build script.
2. **No shimmer.** No two surfaces in the same place. Join them or keep them 1 cm apart. The model check
   counts clashes; the count must be 0.
3. **The style is the workbench's:** hand-painted, chunky, no perfect boxes or circles, every part touching,
   a little hand-made wobble, 2 to 3 main colours per creature, big painted strokes, painted-in shading.
   Silhouette first, then 3 big shapes, then details only where the eye goes (face, weak spot).
4. **Faces with life:** big eyes with a dark pupil and a shine dot. A bit cute-scary, never gross.
5. **Only CC0 or CC-BY packs** whose files may sit in a public repo. Every pack is logged in `CREDITS.md`.
   Never copy names, characters or art from other games; never name another game or artist in a prompt.
6. **Textures must be VRAM-compressed** (F417) and textures are "variant sheets" with worn edges and
   medium variety; the owner calls tweaked paint "blurry circles" and wants bold carved patterns instead.

## 2b. How the owner works with an assistant: new chats, models, helpers

These rules were made with Claude Code, where every step re-reads the whole chat (a Nov 21 check found that
60 percent of all tokens were re-reading). Keep the habit even in another tool: the owner likes short,
focused work sessions and a clean handover between them.

**Starting a new chat**
- Start a new chat for every new task, and when the current chat gets long (in Claude Code the status line
  turns yellow at 80k tokens and red at 150k; red means: finish the current step, then hand over).
- The handover message has a fixed shape so the owner cannot miss it (they said "I nearly missed it" once):
  1. First line: `# 🛑 START A NEW CHAT 🛑`
  2. Second line, as a big heading: `# 👉 FIRST TYPE: /model sonnet` (or opus); never as plain text,
     never only at the end. The owner types the model switch before pasting.
  3. One short line saying why.
  4. A ready-to-paste prompt in one code block, with the same `# 👉 FIRST TYPE: /model …` heading right
     above it. Recipe (`docs/CLAUDE-REFERENCE.md`, "Handoff prompt recipe"), 150 to 300 words, in this order:
     who + model; the task in the owner's words plus F-numbers; the very next step first (numbered, max 5);
     exact `file:function` spots; what is done (commit hashes); what the owner chose (quotes are best);
     what is waiting for the owner; traps found. Leave out the story (that is in the journal) and whole files.
- Before the handover: commit, write the journal entry, merge it, push. The new chat must find everything in git.

**Which model for which job** (owner's rule, Nov 21; default is Opus)
- **Opus:** new systems, design and planning, new 3D models and art rounds, grand ruins, a bug one try did not fix.
- **Opusplan** (Opus plans, Sonnet does the work): jobs that start with design, then a lot of routine work.
- **Sonnet:** following a written plan, clear feedback fixes, small tweaks, tests, placing pieces, docs, journal
  and feedback upkeep, page tweaks, video editing. If Sonnet fails twice on something, say so and suggest Opus.
- **Helpers are always Haiku** (forced in `.claude/settings.json`), with narrow search-and-read jobs and low effort.
  "Where does X happen?" hunts go to a helper that answers with `file:line`, never with file dumps.
- Thinking: medium first, also for big jobs. Suggest heavier thinking only after medium failed twice.
- Reading: grep `docs/CODE-MAP.md` first, then read about 60 lines around the hit. Never read a code file over
  300 lines whole. Never read `JOURNAL.md`, `FEEDBACK.md` or the design specs whole: grep the heading, read
  only that section. Pictures are expensive: look at 1 to 3 screenshots, cropped, not whole sets.
- Run single tests while fixing (`only=<name>`), the whole suite once at the end.
- Keep the prompt cache at 1 hour (`promptCacheTtl` in settings): the owner steps away to play-test.

**Co-operation between chats**
- Several assistants work in the same folder at once. Before giving a to-do list or starting a fix:
  `git pull`, `git log --oneline -40`, grep the F-number in the log, the journal inbox and both feedback
  files. Claim the item with a `🛠 in progress` line in `FEEDBACK.md` and commit that line right away.
  Update the line when you stop, even unfinished. Only commit your own files (another chat's half-done
  files, like `docs/CODE-MAP.md`, stay out of your commit).

## 2c. Skills, packs and tools we download to work better

The owner's standing rule: use free tools, no monthly subscriptions, open source first, and download
whatever skill, pack or repo makes the work better. Everything a model needs must be allowed in a public repo.

**Skills and plugins (assistant side)**
- **GodotPrompter** (`godot-prompter:*`, a Claude Code plugin from the "skillsmith" marketplace): one skill
  per Godot system (`animation-system`, `state-machine`, `ai-navigation`, `godot-debugging`, `godot-testing`,
  and so on) plus agents (`godot-animator`, `godot-game-dev`, `godot-code-reviewer`). Rule: before building a
  **new** Godot system, read the matching skill and follow it; not needed for changes inside a system the game
  already has. The project targets Godot 4.7, Forward Plus.
- The game's own skills in `.claude/skills/` are for the Shorts (video) work: `reel-scripter`, `hook-mining`,
  `b-roll-shot-list`, `on-screen-text-writer`, `eqt-script-doctor`, `viral-hook-writer`, the `remotion-*`
  set, `motion-design`. Marketing, SEO and blog skills are switched off in `.claude/settings.json` and must
  stay off in this project.
- Game-design reading skills the assistant has used: `game-feel`, `audio-design`, `roguelike`.
- Browser tools (Chrome DevTools) to look at the review pages and to use ChatGPT's website for pictures.

**Model packs (all CC0, logged in `CREDITS.md`, stored in `tools/asset_forge/packs/`)**
- KayKit Character Pack: Skeletons (the rig and moves of every skeleton enemy;
  https://github.com/KayKit-Game-Assets/KayKit-Character-Pack-Skeletons-1.0).
- KayKit RPG Tools Bits, KayKit Forest Nature, Quaternius Easy Animated Enemies (the spider),
  Quaternius Fantasy Props MegaKit, Quaternius Stylized Nature MegaKit, flo-bit Low Poly Nature.
- The dwarf himself: Quaternius Universal Base Characters, Modular Character Outfits (Fantasy) and
  Universal Animation Library 1 and 2 (his moves, borrowed by the ghosts).
- Sounds: Kenney packs (Impact Sounds, Interface Sounds, RPG Audio); all creature sounds are built from those.
- Looking for more: itch.io and poly.pizza (filter CC0), Quaternius, KayKit, Kenney. Check the licence
  allows a public repo before downloading; log the pack in `CREDITS.md` the same day.

**Tools (free, on the PC, outside the repo unless said)**
- Blender 5.3 (model builds and checks). Python 3 with Pillow and NumPy (texture painting, page tooling).
- `rembg` (cuts the background from ChatGPT pictures; lives in the 3D helper's own Python environment,
  `ai3d/venv-web`, not in the normal Python). `yt-dlp` for the owner's own Shorts.
- Picture-to-3D tools we tried and parked: TRELLIS (free Hugging Face space, limited GPU time, and a Windows
  build on our own PC), TripoSR, Hunyuan3D 2 mini (shape only, 5 seconds per try on the 8 GB card). They are
  **not** allowed for a final model (rule 1), but they are fine for a quick shape study or a reference.
  Paid picture-to-3D sites (Tripo, Meshy, Scenario) are out: against rule 1 and the free-tools rule.
- Godot add-ons: Voxel Tools 1.7 and GodotSteam, both the GDExtension editions with the official Godot build.
- Ideas worth trying that we noted but never did: Robust Weight Transfer (copy skin weights onto the dwarf
  skeleton so a new body gets all his moves), OpenCV picture-match scoring against a 3-view drawing
  (we have a simpler version in `creature_fit.py`).

## 3. The toolchain

- **Blender 5.3**, not on PATH on the PC: `C:/Program Files/Blender Foundation/Blender 5.3/blender.exe`.
  Build a model:
  `blender --background --factory-startup --python tools/asset_forge/builds/<script>.py -- <out_dir> [only=<name>]`
  Skeleton builds write to `journey/3d/f1362_skeleton/<name>.glb`; copy the `.glb` into
  `assets/models/creatures/` (delete the `_tex` folder next to it first).
- **Model check** (rules 1 to 6, shimmer, floating parts, texture size) must run **inside Blender**
  because it needs `bmesh`:
  `blender --background --factory-startup --python tools/model_check/check_models.py -- <glb>`
  A model is not done until it prints `ok`.
- **Godot tests:** `bash tools/run_tests.sh only=<test_file>` with the `GODOT` environment variable set to
  the Godot console exe. Creature tests that matter: `test_skeleton_miners` (19 checks: bone turn speed,
  hand on tool, shimmer, sizes), `test_brassgate` (27 checks, the Brass Vault and its Captain),
  `test_beetle_charge_cant_be_parried`, `test_snail_turns_before_it_moves`.
- **Every other Godot or Blender run goes through** `python3 tools/quiet_run.py <command>` (folds repeats,
  drops shutdown chatter).
- **Game runs by an assistant are always muted and marked:** `--audio-driver Dummy` before `--path .` and
  `-- claude=<what_you_test>` after the `--`. The game shows an orange "CLAUDE TEST" frame so the owner
  knows not to play it. Close every test game when done. Before starting one: list running Godots, close
  your own leftovers, and never start a new game when RAM is above 85 percent. Test worlds save to
  `user://claude_test_saves`; delete that folder after testing. Never touch `user://saves`.
- **Robots** (scripts in `src/debug/`, started with `-- <robot_name>` on the command line) play the game
  for you and take screenshots. For creatures: `captaincheck` spawns only the Vault Captain in the dungeon
  test world, lets him walk, charge, chop and sweep, screenshots each move from his front and checks the
  shield-block logic every frame (`-- dungeontest captaincheck claude=captain shots=<folder> [burst=1]`).
  `autopilot` gives a general report with screenshots. `artpreview` puts a model next to the workbench.
- **3D review pages:** each creature round goes on a page the owner opens in a browser
  (`tools/art/<name>_page/`, three.js viewer with buttons for each move, Pause, Slow, a scrub slider,
  zoom to head, hand, shield, a notes box). The model is embedded as base64 text (`web/new_<name>.txt`,
  made by `make_web.sh`) because the page host blocks plain `.glb` reads. The page is published as a
  claude.ai artifact; the current one is https://claude.ai/artifact/KPS7RPb3emaSHmHsxX9877 (Vault Captain).
  Owner's page rules: show **only the new version** (never old next to new), nothing above the 3D part,
  no auto-spin, and the person who publishes opens it in the browser for the owner.
- **Important limit of the review pages:** the viewer plays the moves stored in the `.glb`. Anything the
  game does to bones with code (the ShieldArm, the golem and ghost rigs, the arm solvers) is **not** visible
  there. The owner found this out on Dec 14 and wants the viewer to show the real in-game moves (see 8.3).
- **Concept pictures** come from ChatGPT image generation (the owner says "make pictures whenever they
  help"). The picture is the design reference; the model is built by eye to match it. Side-by-side
  picture (reference vs. model, same angle) before calling a model done.

## 4. How creatures are built: three pipelines

### 4.1 Part creatures with code-driven moves (bat, moth, beetle, spider, snail, golem, chain warden)
- Built by hand in Blender scripts (`monster_cave_bat.py`, `monster_soot_moth.py`, `monster_rock_beetle.py`,
  `monster_cave_spider.py`, `monster_rock_snail.py`, `monster_forge_golem.py`, `monster_chain_warden.py`).
  Legs, wings, shell, eye stalks, fists are **separate named parts**, each turning around its own hinge.
- The game moves the parts: `src/combat/critter_moves.gd` (walk in tripods, wing beats, bite and jab moves,
  rear-up and stab), `golem_rig.gd` (joint angles written onto stone parts each frame by a ticker; feet kept
  on the floor), `chain_warden_rig.gd` (punch, 1-2 combo, hook throw; the chain is a rope simulation in
  `warden_chain.gd`).
- `tools/asset_forge/islands.py` checks for loose parts.

### 4.2 Skeleton creatures on the KayKit rig (lost miner, tunnel rat, foreman, vault captain, and all the stock skeleton enemies)
- Source: "KayKit Character Pack: Skeletons" (CC0, `tools/asset_forge/packs/kaykit_skeletons/`). Its rig
  (41 bones, Blender names like `upperarm.r`, `handslot.l`) and its 24 moves are kept.
- `tools/asset_forge/builds/skeleton_body.py` (Dec 13) throws the pack's toy tube body away and builds
  every piece by script along the bone lines: real skull with sockets and jaw, ribs, spine, pelvis, two
  bones per forearm and shin, finger bones closed round the tool, cloak, belt, boots, helmet. Each piece is
  skinned to one bone. Bone thickness `BT = 1.8`. `surface_crack()` shoots rays onto a bone to place cracks.
  `build()` picks an outfit: `rat`, `foreman`, `captain`.
- `skeleton_gear.py`: hand-built picks (`pick()`), the Captain's `battle_axe()`, beards (`beard()`),
  shovel. Minimum thickness `MIN_T` = 1.8 mm.
- `kaykit_miners.py` is the driver: per-creature config (lines ~149-187), applies the body, gear, paint,
  and the custom swings. Run: `blender ... --python tools/asset_forge/builds/kaykit_miners.py -- journey/3d/f1362_skeleton only=<name>`.
- **Custom swings live in the Blender script, not in Godot:** `_diagonal_chop()` (Lost Miner: one big arc
  round the right shoulder, pick point leading), the Rat's sideways whack, the Foreman's two-hand grip
  (`_left_hand_on_haft()`, `two_hand_grip` must run LAST in `build()`, after it nothing may move the hands).
  They use **our own arm solver**, not Blender IK (Blender's IK slid the shoulder 30 cm because the pack's
  arm bones are not joined end to end). Key writing: clear the curve, then write every frame; Blender's
  REPLACE option silently skips keys that sit a hair off whole frames (cost a whole round on Dec 13).
- Godot side: `src/combat/creature_rig.gd` (`CreatureRig`) plays the clips and fades in the ShieldArm;
  `monsters.gd` holds each monster's attack list (`name`, `anim` = clip name, `tell`, `damage`, `reach`,
  `parry`, `knock`, flags like `shield_front`, `shield_always`, `spin_flat`).
- `src/combat/shield_arm.gd` (`ShieldArm`, a `SkeletonModifier3D`) poses the shield arm by code every
  frame for the Prop Warden and the Vault Captain. Since Dec 14 (ChatGPT Astra's rework) it poses BOTH arms
  of the Captain when `shield_front` is set: shield forward and axe tucked back while walking or charging,
  the chop grip corrected, the shield turning with the body in the sweep, and the shield staying up through
  attacks and recovery (so players must get behind him).

### 4.3 Dwarf-rig creatures (ghosts, Iron King, King's Guard)
- Ghosts (`ghost_rig.gd`) float and borrow the dwarf's own mace swings (`mace_1..4`); no ghost-specific
  attack animation was ever made. The Iron King (`iron_king_rig.gd`, `iron_king_arms.gd`) is the dwarf
  skeleton scaled 2x with his own armour and moves. The King's Guard moves (`kg_*`) are parked.

## 5. Status of every creature

Keys in brackets are the names in `src/combat/monsters.gd`.

**Animations improved and accepted by the owner**
- Forge Golem [forge_golem]: stone golem, ~12 rounds, two haymakers, two-fist slam, walk (Dec 8-9).
- Chain Warden [chain_warden]: punch, 1-2 combo, hook throw with a real chain (Dec 10).
- Cave Bat [cave_bat]: real bat body with wing bones; dive attack, wings rise and slam down (Dec 3, Dec 10).
- Soot Moth [soot_moth]: 6-joint wings, bat-style dash through you, embers (Dec 10).
- Rock Beetle [rock_beetle] and Great Rock Beetle [great_rock_beetle]: charge pose, mandibles that open,
  dip, snap and jab; legs kick when hit (Nov 16, Dec 10).
- Lost Miner [lost_miner]: whole skeleton rebuilt; overhead diagonal pickaxe chop after 9 rounds (Dec 13).
- Tunnel Rat [tunnel_rat] ("Bone Rot" in game): rebuilt; sideways right-to-left shovel whack (Dec 13).
- Foreman [foreman] ("The Pit Boss"): rebuilt; both hands on the pick in Pick Crack and Pick Whirl (Dec 13).
- Iron King [iron_king]: own move set (Nov 29-30).
- Rock Snail [rock_snail]: turns in place, hops while turning, only moves forward (Nov 18).
- Halfhelm [halfhelm]: own fight and look (Dec 10).
- Hald Ironbrow [hald_ironbrow] and Tomb Shade [hald_shade]: combo attack.

**Built, waiting for the owner's verdict or play test**
- Vault Captain [vault_captain]: rebuilt Dec 13 (knight armour, battle axe, vault-door shield, bigger helm);
  Astra's two-arm posing committed Dec 14 (commit 3cacd6e8). The owner has feedback still to give.
- Forge Golem: F1307 never stunned, F1308 fall-back death, F1310 haymaker only hits within 0.75 m.
- Chain Warden: full fight in the game since Dec 10, play test pending.
- Rock Beetle: F1190 red charge cannot be parried (a shield still blocks it).
- Cave Spider [cave_spider]: rears up and stabs (Dec 10).
- Foreman: F1342 his first spin can still be parried; it should never be.
- Iron King: F1299 spin speed, F1302 walk speed, F1297 he floats 4 cm in the throne hall (cause unknown),
  and the axe hands sit inside the breastplate (two tries failed, Nov 30).
- Prop Warden [prop_warden]: F1202 spin cannot be parried; F1388 shield-at-side pose (waiting for OK).
- Ghosts: F1348 pass through each other, F1349 lunge reach, F1347 shield moved out (Dec 11).

**Not touched: still the stock KayKit clips (1H Chop, 1H Stab, 2H Chop, 2H Spin, Block, Running)**
- Vault Guard [vault_guard], Shield Guard [shield_guard], Prop Warden body moves, Rune Caller [rune_caller],
  Rune Elder [rune_elder], Bell-Ringer [bell_ringer], Slag Thrower [slag_thrower], Forge Guard [forge_guard],
  Forge Foreman [forge_foreman] (has Molten Pour and Bell Strike attacks but no reworked animation),
  Gearmaster [gearmaster], Smeltwarden [smeltwarden], Master of the Works [master_of_works].
  Their looks were redone Nov 30; only their moves are stock. The owner said on Dec 13 that redoing all
  skeletons is a priority, so these bodies will also need the `skeleton_body.py` treatment eventually.
- The 9 ghosts [ghost_a, ghost_b, ghost_c, ghost_lord, shield_brother, barrow_warden, barrow_keeper,
  hald_shade, hald_ironbrow]: float with the dwarf's mace swings.

## 6. What happened, creature by creature (the struggles)

### Rock Beetle (Nov 15-16, the first one; it set the style)
- Picture-to-3D beetles were rejected as "Play-Doh"; a flat-coloured hand-built one as "Roblox" (toy).
  What finally worked: a ChatGPT turnaround picture, an outline score (`creature_fit.py`, ~80 percent
  match), the shell cut into patches, carved grooves on small parts (painted scratches on small parts
  turn into dark blotches), wear and scratches twice as wide, mandibles instead of tusks, green eyes.
- Bugs: colours typed as paint-program values came out almost white (Blender wants linear colour);
  the tube maker flips when a curve goes straight up (horn looked like stacked blocks, claw like a droplet);
  a Windows path with `\b` became a backspace; a new beetle loaded pure white in Godot and three import
  fixes failed, so the old one stayed in the game for a round.
- Round 8 lesson: moving the legs closer made it worse. **One big change per round.**
- Owner: "I'm happy with this one."

### Rock Snail (Nov 17-18)
- Spiral seam cuts spaced by each point's own distance made a swirl of grooves; stones over the top came
  out as a brick wall; paint too purple. In game: white eyes (the game made one shared copy of the first eye
  material; each eye now keeps its own), a hole in the moustache, moved backwards (hop was timed by the
  clock; now by distance walked), and the player could stun-lock it. F322: only forward movement, turns in
  place first.

### Cave Bat (Nov 18, Dec 3, Dec 10)
- Fur took four tries (thin spikes = hedgehog, scattered tufts, rows = beehive, stuck-on leaves). What
  worked: carving leaf shapes into the skin itself. Belly tint multiplied twice turned it mustard.
- Dec 3 (F1119): owner said bats were too round; picked ChatGPT idea B (real bat body, flies level, head
  first, hangs by its feet from a `hang_feet` marker). First grey try had wings too long and thin; made 35
  percent broader, ears 30 percent taller, wing bones 30 percent thinner. Owner: "this is great."
- Dec 10 (F1182): wings rise in the wind-up, slam down on the bite. A jab pushed the body backwards: the
  monster's front is **-Z inside its holder**, so a sign was wrong.

### Soot Moth (Dec 8-10)
- v0 hand-built with ~200 fur tufts; Blender `Vector()` is 3D (crashed on a 2D sum); the game looked for a
  `_v0` suffix the file did not have.
- v1 (F1317): first build crashed (the left wing was deleted during the right-side join); 337 shimmer
  clashes, fixed by merging body and fur into one piece, then 2, then 8 from chest locks reaching the hips.
- Owner round 2: "the wing flaps are great but need more bones" (4 to 6 joints), the swoop should be a dash
  through you "like the Bat's", every attack should burn and poison, embers trail behind. Claw reach first
  pointed down. Owner: "Okay, this looks great, implement it in the game."
- The game picks a model by counting files; a `NEWEST_ONLY` list was added so old versions do not count.

### Cave Spider (Nov 19, Dec 10)
- Put in Zone 1 as built ("owner wants to test it first"); no new leg code, the beetle's tripod walk
  was reused. F1182: rears up with the front leg pairs raised, then stabs down. Play test pending.

### Forge Golem (Dec 8-9)
- Hand-built rounds went in circles, each fix breaking another part; the owner said "we're going in
  circles". A TRELLIS part-by-part try was rated 1 out of 10 ("back to square one"). Back to hand-built with
  a new method: stone chopped into flat faces with soft edges, baked and painted (`stone_kit.py`). Soft
  lumps read as Play-Doh, flat single colours as Roblox, too many small cuts as gems.
- 15 shimmer spots from double faces; glow on every join looked like neon, so glow is limited to short
  patches; floating straps fixed by `surface_strap`, which ray-casts onto the stone.
- The owner had to say twice that the shoulder should **be** the armour ("you just repainted them"):
  the round shoulder stone had to be removed, not covered.
- Feet sank into the floor. The first fix lifted the hips, but the legs hang from the model, not the hips.
  Real fix: ankles added, feet measured frame by frame. Claude admitted it had said "fixed" without
  measuring. A constant named `IMPACT` clashed with the parent rig's constant and broke the load.
- Owner: no knee in the walk, haymakers never turned, slam "too simplistic"; then "That's the one thing
  that I wanted", two-fist slam "really good".

### Chain Warden (Dec 8-10)
- The hunch leaned backwards (sign); "parent node busy" fixed with `call_deferred`; the hook hung 0.45 m
  instead of 1 m because the chain was laid out before the hand moved (re-lay on the first frame and when
  the hand jumps over 2 m).
- A whole new skeleton body was built before a sketch was shown; owner: "really bad", bones like sticks
  from 10 m. Reverted. **Show a sketch before building a new body.**
- The review page froze at "33.9 of 33.9 MB": tested locally, but the real host blocks `data:` and
  `blob:` reads. Models now ship as plain text and decode in the page.
- Chain: link count shrank each rebuild, divide-by-zero on coincident points, the swing flung the chain
  flat, the far end sprang back six times a second (fixed with a proper rope step: flips 184 to 4), links
  floated apart because spacing was guessed from the thinnest dimension (fixed by measuring the link hole).
  40+ shimmer spots from squashed rivets on curved surfaces (rounder, taller, sunk rivets). The dwarf's
  dodge jumped too early (timed from the arm; now from the chain point that reaches him).
- Owner: concept "Yes, build it"; round 2 "a lot better, but needs a ton more detail, ~10x"; cloth "too
  static and bland"; swing "out of the blue"; hole in the hood, mask too square, legs through the skirt.

### Iron King (Nov 28-30, Dec 8)
- The whole king was one white glow (armour moved on the skeleton, so the check found nothing; record
  parts before dressing). Shield Charge ran through the player. See-through gap under the skirt.
- "Every move ... now they're all broken": weapons turned inside the hand and grew. Fix: the weapon never
  turns; the arm moves; `IronKingArms` keeps the blade 7 cm off the body (the owner's idea).
- The game hung an hour on a new `class_name` not yet imported (run `--import` after adding one).
- Legs slid because walk speed was set only in a function the page recorder never called: measure real
  movement per frame. Axe hands inside the breastplate: unresolved. Floats 4 cm in the throne hall: open.

### Lost Miner (Dec 11-13, the first skeleton rebuild; 10 rounds)
- Rounds 1-3: "way too thin, very few details, the face is a sphere with two spheres". Bones 1.8x
  thicker, real skull, helmet down on the brow, ivory bones with cracks and rivets, beard braid.
- Round 4 bugs: variable name clash crashed the face paint; the cloak push counted the lantern as body
  (cloak stretched); Blender IK slid the shoulder (own solver written); eye splats smeared into black goggles.
- Rounds 5-9 were all about the chop:
  - R5: "the arm goes into his body and just does circles": the solver restarted from the old chop pose
    every frame, so the roll changed each frame; a straight arm at full reach flipped 170 degrees (reach capped).
  - R6: "just a V shape, he should hit with the actual pickaxe point", "move forward a little", "his left
    arm shouldn't jiggle". The calm-arm fixes "did nothing" until the REPLACE key bug was found.
  - R7: handle stuck out like a spear, wrist "rotated in a weird way". The owner used the page's Pause
    button for this (add Pause and a scrub slider to every page).
  - R8: "still not good... this is not how you throw a pickaxe: raise it top right, then without rotating
    put it bottom left with a straight arm, right shoulder to left leg, pointy thing forward." **Root bug
    since round 4:** the script guessed which way the pick head faced from the pack's old chop, 45 degrees
    off, so the head was sideways in every round no matter how the path changed. Measured instead.
  - R8b: "he can hit with the side that is pointing down": lead with the end that needs the smaller turn
    (173 to 27 degrees). R9: "Okay, we got it", then "Yes, this is great".
- Round 10 (look): "bones on the arms more brittle, with cracks, darker, very old, dusty, a little
  creepy", "you broke his tunic" (it draped over the new arm cracks like wings), "beard old and scruffy".

### Tunnel Rat (Dec 13, 3 rounds)
- "Should hit from right to left, like swing horizontally." R1: cape tear holes on an open edge crashed
  the build; the swing tangled on the way home (arm turned 124 degrees, elbow 7 cm from the middle); cap
  sat like a party hat.
- R2: "hat a lot bigger, I can still see the back of his head", "his hand needs to be straight when he's
  attacking" (wrist 143 to 24 degrees, by rolling the forearm first), "white stuff at the end of his
  shovel is odd", "shovel rotated 90 degrees so the thin part hits you".
- R3: "swing further back and then all the way across his body, right now he's swinging but then he's
  poking it" (wind-up 55 to 85 degrees back, sweep 100 to 135 degrees, return round the front). Claude had
  only checked frames up to the hit. **Look at the frames after the hit too.**

### Foreman (Dec 13, 5 rounds, all about the left hand)
- R2: "He's not holding the pickaxe with his left hand whenever he's doing any kind of attacks" (0.3 to
  1.4 m off the handle; only the right-hand path had been checked). Also "don't show me the old version"
  (now a rule for every page).
- R3: "holding it with his knuckles, not around the pick"; "after the whirl his right arm is bent and
  under his armpit". The check had measured the wrist root, not the palm.
- R4: "grab it from the bottom with his left hand"; "left arm sliding towards his right arm on every hit".
  A solver picking "least wrist bend" chose overhand: grip side is a look, not a number.
- R5: "left hand is still outside of the pick when he swings". **Real cause:** the pack moves the weapon
  inside the right hand (the `handslot` bone has keys); the code used the slot's resting spot, so three
  rounds of "0.00 m" checks were wrong because the check shared the code's assumption. Fix: read the slot
  per frame and measure the finished file. Whirl hold 48 cm out and level. Owner: "great, move to the next one".

### Vault Captain (Dec 13-14)
- Round 1 choices: "more knightly" (green-stained brass cuirass, layered shoulder plates, arm and leg
  plates, torn red tabard), a bigger helm with crest, plume, nose and cheek guards, a hand-built battle axe
  (bearded crescent blade, back spike), a round vault-door shield (rivets, hinges, lock bars, six-spoke
  wheel, keyhole). Chop remade with the axe (blade leads, straight arm).
- Build bugs: the shield back came out as a giant cone (a lathe profile with two points at the same height;
  fixed with a slight dome); verdigris looked like army camouflage (softened); the model check found a 0 cm
  loose part (the ring helper divided by zero when the up vector ran along the pommel) and floating shoulder
  lames (two brass straps added).
- Dec 14: ChatGPT Astra reworked the in-game posing in `shield_arm.gd`, `creature_rig.gd`,
  `monster_manager.gd`, `monsters.gd` (committed as found, 3cacd6e8; Brassgate test 27 of 27). Astra also
  removed two flags Claude had set the day before: `spin_flat` (axe held level in the sweep) and
  `shield_drops` (shield drops after a swing). The owner has not said whether that is wanted.
- The owner looked at the review page and saw "exactly the same" model, because the page viewer cannot
  show game-code posing. Pictures and short in-game loops were added; the owner's answer: "the videos
  don't help me, I cannot pause them, I cannot turn them around. I need the 3D model with the new
  animation so I can give feedback." See 8.3 for the half-built fix.

## 7. What worked and what did not (cross-cutting)

**Worked**
- Hand-built by script with a ChatGPT reference picture, then rounds on a 3D page with Pause and a scrub
  slider. The owner's feedback is fast and exact when they can stop and turn the model.
- Carved detail beats painted detail on small parts. Stone chopped into flat faces. Fur carved into the skin.
- Own arm solvers in Blender for swings; measuring the model's real directions and distances.
- In-game robots that print numbers (bone turn per step, hand-to-handle distance, shield influence) and
  take screenshots from the monster's front.
- Checks that run on the **finished file** with a method that does not share the code's assumption.

**Did not work**
- Picture-to-3D for a final model (every time: "Play-Doh").
- Guessing a direction (pick head, model front, hunch sign) instead of measuring: cost rounds on the beetle,
  bat, lost miner and chain warden.
- Checking only the right hand, or only frames up to the hit.
- Fixing by repainting when the owner wants the shape changed ("you just repainted them").
- Trading faults for 3+ rounds with the same method. The owner notices ("we're going in circles").
- Saying "fixed" from the code's point of view without looking at what the owner sees.
- Local tests of the review page (the real host blocks `data:` and `blob:` reads; models ship as text).
- More than 2 render-review rounds without asking the owner (rule from the owner).

**Owner preferences worth knowing**
- One set of changes per round; "8 out of 10 is good for now", they cross it off and improve later.
- Medium thinking first; short chats; questions as multiple choice.
- Chunky, aged, damaged, a little creepy. Never perfect boxes or circles. Bold readable textures.
- Big heading "GO PLAY TEST THIS NOW" as soon as a change is in the game.
- Loves things like the crusher chains (reuse `chain()` from `dungeon_rootwood.py` for any chain).

## 8. Open work, in order

### 8.1 Vault Captain (the current item, F1362)
- Get the owner's feedback on the Dec 14 state and do the next round. Expect notes on the arms and the
  swings (judge those in the game, not on the page), and on the look (armour, helm, axe, shield).
- Decide with the owner whether `spin_flat` and `shield_drops` should come back.

### 8.2 The rest of F1362: every remaining skeleton body
- Vault Guard, Shield Guard, Prop Warden, Rune Caller, Rune Elder, Bell-Ringer, Slag Thrower, Forge Guard,
  Forge Foreman, Gearmaster, Smeltwarden, Master of the Works. Same recipe: `skeleton_body.py` outfit,
  gear in `skeleton_gear.py`, config in `kaykit_miners.py`, their own swings, a review page, then the game.
  One creature at a time, owner's OK before the next.

### 8.3 Review pages that show the real in-game moves (owner's request, Dec 14)
- Half built and **uncommitted** on the PC when this was written:
  `src/debug/captaincheck.gd` gained a `bake=<file.json>` option: it listens to the skeleton's
  `skeleton_updated` signal and writes every bone's local position, rotation and scale for every frame of
  each move (walk, Shield Charge, Axe Chop, Shield Sweep, rest), as the game poses him. Godot keeps the
  modifier results in the bone poses while that signal fires, so the ShieldArm posing is included.
  `tools/art/f1362_skeleton_page/web/index.html` gained an "In the game" button row that turns that file
  into three.js clips on the same bones (bone names cleaned the way three.js cleans node names, tracks
  keyed by bone uuid). It was never published or checked in a browser. Finish it, or throw it away if you
  solve it another way (for example baking the posing into the `.glb` as extra clips).
- The same idea serves every creature whose moves are code-driven (golem, chain warden, ghosts).

### 8.4 Waiting for play tests (built, unconfirmed)
- Golem F1307/F1308/F1310; Beetle F1190; Spider rear-up; Foreman F1342; Iron King F1297/F1299/F1302 and
  the axe hands in the chest; Prop Warden F1202/F1388; Ghosts F1347/F1348/F1349.

## 9. Where things live

- Design: `docs/superpowers/specs/2026-11-14-dwarf-survival-game-design.md`,
  `docs/design/combat-and-monsters.md`, `docs/design/creature-craft.md`, `docs/design/monsters-first-three.md`.
- Rules: `CLAUDE.md`, `docs/art/MODEL-RULES.md`, `docs/art/CREATURE-STYLE.md`, `docs/CLAUDE-REFERENCE.md`.
- Code map with every function and line: `docs/CODE-MAP.md` (grep it, do not read it whole).
- Monsters: `src/combat/monsters.gd` (stats and attacks), `monster.gd`, `monster_manager.gd`
  (`_shield_blocks`, spawning), `creature_rig.gd`, `shield_arm.gd`, `critter_moves.gd`, `golem_rig.gd`,
  `chain_warden_rig.gd`, `warden_chain.gd`, `ghost_rig.gd`, `iron_king_rig.gd`, `iron_king_arms.gd`.
- Builds: `tools/asset_forge/builds/` (see section 4), kits `kit.py`, `creature_kit.py`, `stone_kit.py`,
  `tools/asset_forge/islands.py`, `creature_fit.py`.
- Checks: `tools/model_check/`, `tests/test_skeleton_miners.gd`, `tests/test_brassgate.gd`.
- Robots: `src/debug/captaincheck.gd`, `autopilot.gd`, `artpreview.gd`, `dwarf_studio.gd`.
- Pages: `tools/art/f1362_skeleton_page/`, `f1343_miner_gear_page/`, `iron_king_page/`, `kings_guard_page/`;
  model outputs under `journey/3d/`.
- Models in the game: `assets/models/creatures/`, `assets/models/monsters/`. Credits: `CREDITS.md`.
- History: `JOURNAL.md` (append-only, grep headings), `FEEDBACK.md`, `FEEDBACK-done.md`.
