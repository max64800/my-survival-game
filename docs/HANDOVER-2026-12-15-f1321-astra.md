# F1321 shrine walking review

Use Astra for a fresh walk through the ledge shrines. Verify the dwarf reaches the rune at walking speed with no jump, and look at feet, body clearance and camera from the approach and the side. Use one visual feedback round.

- Start with layout 30 seed 7 at `(299.1617, -22.00401, 197.8891)`. The automated route measured a 0.783 m rise against its 0.55 m limit.
- Compare layout 30 seed 42 at `(-260.906, -13.24724, 185.6109)`. The automated route measured a 0.553 m rise.
- If either walk fails, record the first point the dwarf stops and what catches. Use normal movement first. Free camera is F4 in a dev build. Compare with layout 31 only if it helps locate the problem.
- The shrine tally is a separate open F1321 check. The earlier run found 10 in seed 42 and 9 in seed 7 against the required 12 each. Keep the approved three styles and the existing test limits.

Check Godot, Blender and available memory before launching. The scratch project uses an isolated profile. Wait for the shared slot before starting a visual run. Use Godot 4.7.2. The game launch uses muted audio and the test badge.

```sh
scratch=/tmp/dnf-f1321-mac-i44kgber
review_log=$(mktemp -d "$scratch/shrine-review.XXXXXX")
QUIET_LOG="$review_log/seed7.log" python3 tools/quiet_run.py \
  "$HOME/Applications/Godot.app/Contents/MacOS/Godot" \
  --audio-driver Dummy --path "$scratch/shrine-review-project" \
  --script res://shrine_walk_review.gd -- seed=7 layout=30 nomonsters claude=f1321-shrine manual=1
```

Use `seed=42` and a different log for the second shrine. The runner places the dwarf at the approach and waits for the player when given `manual=1`. Omit that argument for the normal dwarf controller to follow the test waypoints and save a screenshot where it stops. The scratch script passed the standalone syntax parser. It still needs its first run in Godot. A fallback copy is in `.dnf-codex-tools/f1321/shrine_walk_review.gd`.

The original geometry trials are backed up in `.dnf-codex-tools/f1321/cave-access-unverified.patch` and `shrine-second-attempt.log`. The wider landing left a 0.71 m rise in seed 7. The solid shelf made the steps worse. Start the review with the current game geometry.

The ladder and dungeon fire patch is local commit `96781e61`. All eight focused checks passed, along with the layout 30 comparison for both seeds. The isolated tower trace measured a 200 ms step against the 80 ms limit. A wall, door and triangular floor model were still loading when the rebuild tried to place them. See the F1321 journal entries for raw log names and final suite status.
