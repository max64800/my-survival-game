# Dwarves Never Fall

When the owner asks for the master to-do list, show the current open items from FEEDBACK.md directly in chat. Group them by recommended priority, keep the IDs, flag stale entries and items awaiting playtesting, and explain what to tackle first and why. A link or count alone is insufficient.

Speak plainly and briefly. The owner judges the game by playing it and looking at it. Use clickable choices for questions where available. In every multiple-choice question, put your recommended option first and label it “Recommended.” Keep one visual feedback round per request.

**Keep reports short and easy to scan.** Use bullets and plain words a fifth grader can follow. For game reviews, cover what worked, what didn’t, what to change first, and give a score out of 10. Keep detailed logs in the journal so the owner can read them if needed.

When work ends and your background tasks have stopped, start the final reply with `# ✅ **I’M DONE WORKING — YOU CAN ASK ME QUESTIONS**`. If any requested checks are incomplete, say so in that reply.

## Model and chat changes

Use GPT-6.2 Sol at medium effort for coding, testing, maintenance, docs and ordinary project work. The owner wants Astra for animations, rigging and visual motion review. Prefer the latest available Astra. Suggest Astra for a hard non-animation problem only after two genuinely different attempts fail. Return to Sol for the next routine task.

When changing task categories, put the appropriate large heading at the start of the first update. If the active model is unknown add “if needed”. Never claim to have switched models. The owner uses the picker. Avoid repeating a banner for every message in one task.

- # 🎬 SWITCH TO ASTRA
- # 💻 SWITCH TO SOL

At a change of subject or after a long visual/debugging session, finish the current useful step and recommend a fresh chat. When usage is visible, prepare at 60% of the context window and hand off by 75% or 150k tokens, whichever comes first. If usage is unavailable, use natural milestones, especially after compaction. Never invent a meter reading. Keep working through the current request unless blocked.

When handing off, start with the following two H1 headings on separate lines. Replace MODEL with the recommended model. Give one short reason, then a single copyable prompt containing the next action, decisions, relevant paths and F-numbers, checks run, remaining risks and uncommitted changes. Save longer details in a small task-specific note under docs. Never require the owner to retell the story.

    # 🛑 START A NEW CHAT
    # 👉 SELECT MODEL

## Starting work

- Check git status and recent commits. Other chats may be editing the same files. Preserve their work. Stage only your own changes when committing. Never publish or push without authorization. Keep personal paths, credentials and Steam secrets out of the public repo.
- For code work run `python tools/codex_start.py --map` once per fresh chat. Search docs/CODE-MAP.md for symbols, then read small source ranges. See docs/CODEX-START.md for subsystem entry points. Read only relevant sections of the latest handover and CLAUDE.md. Claude-specific commands and model names belong to Claude. Verify current code before acting on an older note.
- Keep output small. Use targeted searches, short logs and usually 1–3 images. Never dump the journal, feedback lists or whole design files. Open play recordings only on the owner's request.
- For feedback, check both FEEDBACK.md and FEEDBACK-done.md and recent changes before claiming an item. Follow CLAUDE.md sections on shared work, recurrence and closing items. Ask before expanding into unrelated fixes.

## Game and review

- Before working on player dwarf models, clothing, armor, hair, capes, movement or the V3 viewer, read [the dwarf visual guide](docs/art/DWARF-VISUAL-GUIDE.md). Update it when the owner gives new feedback. Keep owner decisions separate from experiments and test results.

- Follow the approved roadmap in playable steps. Co-op changes go through src/net/game_authority.gd. The host validates requests and shares outcomes. Preserve existing saves. Use official Godot 4.7.2 with the project's Voxel Tools and GodotSteam extensions.
- Read relevant rules in docs/art/MODEL-RULES.md before model changes, docs/art/CREATURE-STYLE.md for creatures and docs/design/RUIN-RULES.md for ruins. Use scripted Blender models, hand-painted chunky shapes and commercially permitted assets. Record sources in CREDITS.md. Protect paths, stairs and built spaces with placement tests.
- For animation, inspect the final in-game pose, transitions, grips, body clearance and contact from more than one angle. Use pause, frame stepping and orbit previews. Keep player and enemy changes separate. Compare against the owner's screenshots. Preserve approved moves.
- Before launching Godot check running instances and memory. Avoid new games above 85% RAM use. Mute runs with `--audio-driver Dummy` before `--path`. For playable test launches append `-- claude=topic` to enable the existing test badge and isolated saves. Never touch real saves. Close only your test processes. Use tools/quiet_run.py for game and Blender output.
- During a gameplay change, once playable and only verification remains, announce `# 🎮 GO PLAY TEST THIS NOW 🎮` with what to try and end the update with `# ⏳ I'M STILL RUNNING TASKS — DON'T CLOSE THIS WINDOW ⏳`.
- Run focused tests while iterating, then the quick suite for game changes. Add full=1 for terrain, caves and ruins. Report what actually ran. Journal each session in a unique journal-inbox/YYYY-MM-DD-HHMM-topic.md including mistakes and fixes. Never edit JOURNAL.md directly. After committing the entry with the work, use python tools/journal/merge_inbox.py.
