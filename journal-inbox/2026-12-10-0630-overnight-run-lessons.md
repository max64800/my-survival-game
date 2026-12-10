# Overnight run (Dec 10): how it went

**What we did:** the owner asked for 3 batches of 10 visual items overnight. Built and pushed: F1181 (dwarf death fall + sword parry move), F1182 (beetle, spider and bat attack/hurt moves), F686 (rootwood logs), F422 (Rune Slab + shrine rune stones), F1209 (hammer head out of the hair while running), F765 (off-screen hit arrows). Checked: F280 looks fixed already. Handed back: F1297 (probe ready, run on the PC), F1153 (needs the world where the smoke was missing).

**Mistakes and hurdles:**
- Claude started 3 workers at once, each in its own git worktree. Each needed a full Godot import, and together with another chat's import the Mac's load average reached ~129. Imports and test runs hung for 1.5-3 hours. Fix: killed the stuck runs (a killed Godot under `run_tests.sh` just starts the next test, so stop the runner itself), then ran one worker at a time in the one worktree that was already imported.
- Workers that inherit a long chat run out of room after 1-2 items. Short briefs and a cap of 3 items per worker worked better.
- The open list ran out: nearly every open item is built and waiting for a play test, or needs an owner choice. The owner chose: play test first, then fixes.
