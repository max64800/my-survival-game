## Dec 2, 2026: Music waits for the world, locked recipe shadows (F877, F801)

**What we did**
- **Music waits (F877):** the music used to start while the "Digging out the cave…" cover was still up. Now the music player starts out "waiting" and stays silent. The moment the cover hides, the game tells it to begin (`waiting` in `music.gd`, switched off in `main.gd` next to `hud.set_loading(false)`).
- **Recipe shadows (F801):** in the craft menu, everyday recipes you haven't found yet now show at the end of their tab as a dark picture with a "?". You can't click them. Hovering says "Not found yet. Keep exploring!". The owner chose that ruin, dungeon and rune recipes stay fully hidden, so ruin blueprints stay a secret (F637). A tab where you've found nothing yet stays hidden, so its picture can't give anything away.
- One new test each: `test_music` (no music while loading) and `test_craft_play` `locked_recipes_show_as_shadows`. Both pass.

**Mistakes and hurdles (and fixes)**
- At first every test crashed. It wasn't this work: the Hammerfall chat's last commit had cut the pendulum blade trap line in half in `mine_traps.gd`. Another trap's 3 lines (F1077, the side anvil) were stuck in the middle of it, so the game couldn't load at all. With the owner's OK, Claude moved the 3 lines back (no numbers changed) in its own small commit.
- `test_craft_play no_free_shield` still fails ("planks not used up"). It only uses the crafting rules, not the menu, so it was broken before this work. Left for a later chat.
