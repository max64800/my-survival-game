## 2026-12-02 — Place names read out in runes, and shorter names

**What we did**
- The owner wanted the "place found" popup to feel epic, letter by letter like subtitles, instead of the old all-at-once fade.
- Claude made a preview page with 5 styles (subtitle, ember rise, chisel strike, slow breath, rune decode). The owner picked
  **rune decode**, asked for it slower and in a better font; a second page showed it slower in 5 fonts and the owner picked **IM FELL English**.
- In the game (`src/ui/compass.gd` `show_title` / `reveal_bbcode`): "Ruin found" fades in, then each letter of the name
  flickers through 7 glowing blue runes (0.12 s each), lands with a small white flash, and a new letter starts every 0.325 s.
  It holds 3.5 s, then fades out. New fonts: IM FELL English SC + Noto Sans Runic (both OFL, in CREDITS.md).
- Shorter names everywhere (popup, map, blueprint book, recipe scrolls, test menu, blueprint files):
  ruins Brick Brewhall, Stone Hall (was Prow Hall), Smeltery Forge, Crown Keep, West Mine; dungeons Moss Gate, Lamp Tunnel,
  Pell's Dig, Root Mine, Hald's Tomb, Quiet Graves, Brass Vault, Shield Hall, Orrin's Watch, Ember Deep, Hammer Works,
  Cinder Foundry; "The Great Hall" is now "Great Hall". The old buildable "Stone Hall" blueprint is now "Small Stone Hall".
- New test: `tests/test_place_title_reveal.gd`.

**Mistakes and hurdles**
- Claude's first preview showed a dungeon called "Orrin", which doesn't exist (it was "Vigil of Orrin Stonejaw"). Fixed by
  reading the real name list from the code before giving it to the owner.
- The owner wrote "Stone Hall" with no old name. Claude asked which ruin it replaced, and found a clash: a buildable
  blueprint was already called "Stone Hall". The owner chose to rename that blueprint "Small Stone Hall".
- Claude first thought Godot wasn't on the Mac (`which godot` found nothing); it lives in `~/Applications/Godot.app`.
- A first test count was wrong: the space between words also gets a colour tag, so "Crown Keep" has 10 coloured parts, not 9.
- Only text the player sees was renamed. Code ids (`prow_hall`, `mossgate_hold`…), file names and comments keep the old
  names, so saves and tests still match.
