## 2026-12-04: smoother caves, saved for real (F1120)

**What we did:** the worn-floor fix from Dec 3 (see "smoother caves to walk through") was finished but never saved; it
sat on a side branch mixed with two other chats' work. Today it went into the game: layout 24, worn tunnel and cavern
floors. The check `test_worn_floors` passed (tunnel floor ledge steps 1.25%, was 4.09%; took 5 minutes).

**Mistakes and hurdles (and fixes):**
- The cave file (`cave_maker.gd`) on the side branch also held the Kingdom Door chat's start hall (layout 23). I copied
  only the worn-floor lines by hand, not the whole file.
- While my test ran, the Kingdom Door chat put its hall lines back into the same file. A normal save would have swept
  them in. Fix: I built "the last saved file + only my lines" separately and saved just that, so their lines stay
  unsaved for them. I left a placeholder line for layout 23 so the numbers stay in order.
- Another chat's save (loading screen to-dos) picked up my test file and journal note, because all chats share one
  "ready to save" list. Nothing was lost; I told the Kingdom Door chat about it.

**Left:** the owner's play test on a NEW world (old worlds keep their old floors).
