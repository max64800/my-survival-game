# Dec 11: Pell's Dig: parry rules (F1340, F1342) and the spin sound (F1341)

**What we did**
- F1340: you can't parry in the middle of your own swing any more. The game remembers when you pressed block (that starts the short "parry window"). Now a press during a swing doesn't count, and the window reads as closed while a swing is going. Holding block still guards you.
- F1342: the Pit Boss's spin was set to "only a shield parries it", which is why the owner could sometimes parry it. It is now "nothing parries it", like the Prop Warden's spin (F1202). Updated the Lampwick test that checked the old value.
- F1341: found the dull sound. It's "hit_blunt", which plays for every armed enemy's blow on you (F1198 put it there to stop the "zing"). The F1336 sound page chat is building a page to listen to fight sounds, so I sent them this one to add, and the owner picks once.

**Mistakes and hurdles**
- The main folder is behind and full of other chats' unsaved edits, so the work was done in a separate copy (a worktree). Godot can't run there (no import cache), so no tests or game runs were done. The changes are 3 small lines plus 1 data value, but nobody has tried them in the game yet.
- My first idea for the spin was to look for a "first spin" special case. It was simpler: the whole whirl had one parry setting.
