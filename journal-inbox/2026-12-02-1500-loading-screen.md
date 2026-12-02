## Dec 2, 2026: A nicer loading screen (F1097)

**What we did**
- New loading screen piece, `src/ui/loading_screen.gd`. Both screens now use it: "Making your world…" (main.gd) and "Digging out the cave…" (hud.gd). Before, they were two plain dark boxes, built separately.
- **Pictures:** 7 real game screenshots (the Steam page shots from Nov 18: the tower under the stars, the dwarf, the Rock Beetle, the Rock Snail), shrunk to 1280×720 JPGs in `assets/ui/loading/` (680 KB for all). A new one fades in every 6 seconds. Only the picture on screen is loaded, so loading stays fast. Logged in `CREDITS.md`.
- **Tips:** 16 short tips taken from the real keys and features (dig, lantern, map, skills, beds, Rebuilding Chest, cold, smelting…). A new one every 7 seconds.
- **Smooth bar:** it glides toward the real progress, never goes back, moves at most about 2.5% per frame (even after a freeze), always creeps a little, and stops at 97% until the world is really ready. The second screen carries on from where the first stopped, so the bar doesn't jump back.
- Test `tests/test_loading_screen.gd`: the bar rules above, and every tip and picture exists.

**Mistakes and hurdles (and fixes)**
- The plan was fresh pictures from the photo robot (`photo`). On the Mac the first world ran 14 minutes and took no pictures (known: on the Mac "ready to play" never comes for robots). Stopped it. The owner suggested the Steam page shots instead, and that worked.
- One of the 8 Steam shots (the second beetle shot) has a name tag and a black strip, so it was left out. The shots are dark, so the dark tint over them is light (20%).
- The new test first used `assert_true`, but this project's test helper calls it `check`. Fixed before the first run.
- The Mac wouldn't let Claude take a screen picture of the running game, so the look was not checked by Claude. The game log showed no errors.
- Later: newer pictures of the caves, glowing groves and crystals (photo robot on the PC) would show more of the game. Just drop them in `assets/ui/loading/` and add their names to `PICS`.
