## Dec 5, 2026 (night shift 2): swings with rhythm, subtitles, Steam Deck text (F786, F760, F763)

**What we did**
- **F786 swings with rhythm.** Every swing (sword, mace, great axe; the ghosts and the King's Guard use the same moves)
  now winds up slowly, snaps into a strike twice as fast as before, follows through fast and settles at half speed.
  The blow still lands at 40% of the swing, so timing and damage are unchanged. One shared function does it:
  `DwarfGreatSwing.rhythm_time` (RHYTHM = 2, SETTLE = 0.5; 1 and 0 give the old even swing). Test: `test_dwarf_fist.test_swings_have_rhythm`.
- **F760 subtitles.** New `src/ui/subtitles.gd`: words in a dark box above the hotbar, on by default, Small/Medium/Large
  in Settings > Audio. No voice lines exist yet (F739), so for now picking a size shows a sample line. Voice lines will call
  `Subtitles.say("Dwarf", "...")`. Test: `test_sound_settings.test_subtitles_and_interface_size`.
- **F763 Steam Deck text.** New "Interface size" slider (Settings > Display, 100–130%) that makes every menu bigger
  (`SoundSettings.set_ui_size`, the window's content scale). The 3D resolution slider was already there ("Picture
  sharpness", FSR). The two words smaller than 12 px (hotbar key numbers, the craft "UP" tag) are 12 px now.
  Checked the start menu at 1280x800: at a bigger size, Settings now goes under the menu instead of off the edge
  (`test_menu.test_settings_go_under_the_menu_on_a_narrow_screen`).
- **Fixed a broken game (not ours):** `monster.gd` had parse errors from commit 0bc27730 (the Crucible Captain's
  wall-crash check sat in the wrong branch, and two new functions were pasted inside `_draw_trail`). Moved them; pushed 15435bcc.

**Mistakes and hurdles**
- The whole game wouldn't compile because of the monster.gd break above, so every test failed at first.
- The worktree had no generated `.jpg` model pictures (ignored by git), so tests failed until I copied `assets/` over.
- `only=a,b` with a comma list runs 0 checks: `only=` takes one name. Ran each file on its own instead.
- My first test used `get_tree()`; tests here use `tree`.
- My first recovery curve slowed to a dead stop at the end, so ghosts jolted when easing back to their arms
  (`test_ghost` mace check 4.5x). Changed it to end at half speed.
- `test_ghost.test_the_mace_eases_back_without_a_jump` still fails for ghost_c (5.6x at 128%), **but it fails the same with
  the old even swing**, so it was already broken before tonight (not fixed here).
- The first screenshot at 150% interface size showed the menus running off the screen. Capped the slider at 130% and
  made Settings stack under the menu on narrow screens.
- macOS `sed` turned my "add a line" into one long joined line twice; fixed by hand.
- I couldn't delete `user://claude_test_saves/shot.cfg` (the worktree guard blocks folders outside it); the game clears it after a day.
