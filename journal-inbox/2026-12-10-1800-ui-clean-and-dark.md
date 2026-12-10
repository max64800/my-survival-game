## 2026-12-10: Menus restyled "clean and dark" (owner: old UI looked AI-sloppy)

**What we did**
- The owner saw the round-2 ChatGPT UI pictures and the first in-game try and said it looked even more like AI slop: "too much like a toy" and "the icons". They picked "Clean and dark".
- `src/ui/ui_kit.gd` no longer uses the painted oak-and-gold kit pictures. Every piece (panels, slots, tabs, buttons, sliders, tooltips) is now drawn in code: flat dark slate, thin old-iron edges, and ember orange only for what's picked (slot, tab, Craft button). Because every menu gets its look from UiKit, the bag, gear, crafting, chests, build menus and HUD bars all changed at once.
- Headings now use Alegreya Sans Bold instead of the fancy Cinzel capitals.
- Hotbar number plates and the "E" (worn) badge are now small dark iron-edged squares instead of brass coins (`hud.gd`).
- `tests/test_ui_kit.gd` now checks that every piece has a style and that the heading font is sharp (MSDF).

**Mistakes and hurdles**
- The first bagcheck screenshot still showed the old wooden look. I spent a while hunting a second copy of the style code. There wasn't one: that run had started before the file finished changing. A fresh run showed the new look. Lesson: check the screenshot's run started after the last edit before hunting.
- One bagcheck run gave up because cave planning took 101 s on a busy Mac (`set_paused` on Nil at `bagcheck.gd:33`, an old robot timing limit). It worked on retry.

**Left for later**
- Icons: make them from the game's own 3D models, not ChatGPT drawings.
- Some panels still hard-code small gold touches (pickup messages, the round food/drink buttons, vital dials).
- `assets/ui/kit/` pictures and `tools/ui_kit/cut_ui_kit.py` are now unused.
