## 2026-12-07: Rescued work that older chats left unsaved (map marks, secret tunnels, zone 1 only, copper/tin look)

**What we did**
- The owner pasted the Next Fest prompt (F307, F308, F757, F311) into two chats. This chat found the other chat's claim
  9 seconds old, asked by message, and stepped back. The other chat is doing Next Fest.
- The owner then picked "rescue unsaved work". Older chats had finished work but never committed it:
  - map marks F1167-F1170 (Dec 5, with its journal entry already written),
  - secret tunnels F108 (Dec 4, never journaled),
  - zone 1 only F1152 and the copper/tin ore look F1151 (Dec 5-6).
- Sorted every loose file by job, asked the running F1177 chat which files were its own (only `cave_maker.gd` and
  `dungeon_map.gd`), and committed the rest in two commits (20436bcd, 85090942). The F1177 chat commits
  `cave_maker.gd` whole, which also holds the old layout 25/27 parts.
- Tests: `test_map_pins`, `test_map`, `test_zone1_only` pass. The terrain shader compiles (small scratch script that
  draws one box with it).
- Added the copper/tin ChatGPT sheets to CREDITS.md and updated FEEDBACK.md (claims removed, what's left written down).

**Mistakes and hurdles**
- The same prompt in two chats almost meant the same work twice. Checking `git log` right before starting caught it.
- Uncommitted work from three chats was mixed inside the same files (`main.gd`, `game_authority.gd`, `cave_maker.gd`).
  Committing those two files whole was fine because both their parts were rescued together; `cave_maker.gd` was left
  to the chat that is still editing it.
- `test_secret_caves` fails one check: worlds fit 2 cracked walls, not 3-4. Saved as is and written under F108 as
  "left to do".
- Claude added the CREDITS line to the bottom table first (the video's store pictures), then moved it into the AI-made table.
- Lesson: a chat must commit its work before it ends, even when it's half done. Loose files can be lost by any chat.
