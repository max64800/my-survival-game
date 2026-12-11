## Dec 11: Mossgate Hold play-test fixes (beetles, spike pit, recorder)

**What we did**
- **F1334, beetles dazed twice as long:** after a charge a beetle now sees stars for 5 s (was 2.5 s). Each creature can
  have its own `charge_stars`; only the two beetles use 5 s. Test: the charge test checks about 5 s are left.
- **F1335, beetle charge hit sound:** when a beetle's charge rams the dwarf, you now hear its shell knock into you, low and
  heavy (`shell_clank`, a real CC0 recording already in the game), on top of the dwarf's "oof".
  Before, beasts made no hit sound of their own (F925), so a charge was nearly silent.
- **F1331, beetles don't climb:** removed `climbs = "walls"` from the Rock Beetle. Snails and spiders still climb.
  Updated the climbing tests and the climbing decision page.
- **F1327 🔁, spike pit left 1 HP:** found the real cause. The dev menu's dungeon test gives the dwarf the
  **Unbreakable** skill (a killing hit leaves you at 1 HP, once every 10 minutes). The pit's instant death was a
  "killing hit", so Unbreakable saved the owner. F1222 (raising the kill zone) never could have fixed that. Now an
  instant-death trap (spike pit, chasm, crusher) goes straight through Unbreakable.
- **F1337, no recording of dev-menu dungeon tests:** the game adds "– Dungeon test" to its window title when the dev
  menu starts a dungeon test. The recorder sees that, stops recording, deletes that video and makes no session folder.
- **F1330, red glow:** it was the glowing crystals the game puts on a crested (elite) beetle's back. The owner said
  they look like red spikes and picked "no crystals at all". Beetles now wear none (like bats and spiders since F1029);
  they are still tougher and still drop their crystal.

**Mistakes and hurdles**
- The main folder couldn't `git pull`: other chats had unsaved work in the same files (FEEDBACK.md, monsters.gd,
  mine_traps.gd...). Fix: did the work in a separate clean copy (git worktree) of the newest version, committed and
  pushed from there, and copied the same changes into the main folder as a patch so the owner's game has them too.
- First guess for F1327 was "the kill zone is still too low", like last time. Reading the damage code showed the
  Unbreakable skill. Lesson: when a fix "can't" fail and still does, look at what happens after the hit, not just the hit.
- The recorder script uses Windows line endings, so the first text replacement didn't match. Fix: convert, edit, convert back,
  then checked the script still parses.
- First F1330 question offered "keep it" as the recommended answer; the owner had already said (with a screenshot Claude
  didn't see) that it looks bad. Asked again with the right choices.
- While pushing, another chat's commit had cut the `thud` sound everywhere (owner's pick, F1329), and it had
  changed the same hit-sound function (Pit Boss spin, F1341). Merged both: the beetle charge keeps only the shell
  knock, and the function takes both the attack name and the charge flag.
- **New rule (owner):** every "GO PLAY TEST THIS NOW" message now ends with a second big heading,
  "I'M STILL RUNNING TASKS: DON'T CLOSE THIS WINDOW". Added to CLAUDE.md and Claude's memory.
