## Dec 1: Claude's mistake: `git commit -a` swept in other chats' work

**What happened:** While saving the owner's answers for F1020 (skeletons stop at the healing fountain room's round door)
and F1026 (ghosts: less health, same XP), Claude used `git commit -a`. That commits *every* changed file, so 115 half-done
files from other chats (icons, models, dungeon scripts) went into the commit and were pushed.

**Fix:** `git restore --staged --source=HEAD~1` on those 115 files, then a new "undo" commit. This changes only what git
has saved, not the files on disk, so the other chats' work is still there, uncommitted, just as they left it. No force-push.

**Lesson:** In this shared folder, never `commit -a`. Always `git add <my files>` and then commit.
