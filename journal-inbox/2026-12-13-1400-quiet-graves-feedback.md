## Dec 13: Quiet Graves (dungeon 6) play test logged

**What we did:** the owner asked which dungeons were already play-tested. Answer: 1-5 (Moss Gate, Lamp Tunnel, Pell's Dig, Root Mine, Hald's Tomb), all on Dec 11. Checked the PC copy was up to date (only journal commits not yet on GitHub), then the owner played dungeon 6, Quiet Graves, and gave 10 notes with 7 pictures. Logged as F1367-F1376 in FEEDBACK.md. The owner loved the round and half-round rooms.

**Mistakes and hurdles:**
- Claude's first answer named only 4 dungeons from Dec 11 and forgot Lamp Tunnel (dungeon 2). It searched for a few names instead of going through the game's own list (`src/world/dungeon_list.gd`). Fixed by checking every dungeon in that list against FEEDBACK.md.
- Hitting a ghost sounds wrong again (F874 → F1373 🔁): the Nov 25 cloth sound swapped "a bell" for "a blanket". Next try must be a different kind of sound.
- The parry now sounds like wood. Probably because the Dec 11 sound-page picks cut "the ring after a parry" (e89aef5d). The owner wants the old metal one back (F1371).
