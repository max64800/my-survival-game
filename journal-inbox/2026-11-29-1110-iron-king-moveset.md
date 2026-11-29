# The Iron King's moveset, round 1 (F981)

**What the owner asked (Nov 29):** "because he's big, I want his attacks to be telegraphed. And a little bit slower."
So every attack needs a clear warning before it hits, and a slow blow. No new animation clips: he reuses the dwarf's own moves.
There are 3 phases, and it has to be co-op ready.

## What we did
- **His fight brain** (`src/combat/iron_king_brain.gd`, new). It runs only on the host, the player who runs the game.
  - It has two small lists of "what am I doing now":
    - the phase: hammer + shield, then greataxe at 60%, then ghost rage at 25%
    - the act: walk to you, attack, rest
  - Each attack is one line in a table: how long the wind-up, the hold, the blow and the recovery take, the shape of the blow on the floor, its reach and its damage.
  - The brain hands out "move orders". These are small notes like "chop, here, facing there, at this speed". Every computer plays the same note, so every player sees the same thing.
- **The body plays each order in 4 stages** (`src/combat/iron_king.gd`):
  1. **Wind-up:** the dwarf's own move plays up to the top of the swing. A low warning sound plays and the weapon starts to glow. The blow's shape appears on the floor and fills up from him outward.
  2. **Hold:** he holds it there, shaking with the weight. A sharp sting sound plays.
  3. **Blow:** the strike lands when the floor shape is full.
  4. **Recovery:** a long, heavy pause. That is your chance to hit back.
- **6 attacks:**
  - Phase 1: Shield Bash, Hammer Slam (with a shockwave ring), Shield Charge (a long lane on the floor)
  - Phase 2: Greataxe Chop, Greataxe Spin
  - Phase 3: faster tells (never under half a second), rings of ghost fire after each axe blow, and Fade and Rush (he breaks into ghost dots and gathers again right behind you)
- **Phase change 1:** he smashes his shield on the floor and it breaks into two halves that stay lying there. The halves are his own shield model, cut in two by a small shader (`iron_king_cut.gdshader`), so the model itself isn't changed. Then he takes up the greataxe.
- **The floor warnings** (`src/combat/iron_king_marks.gd`) are "decals", pictures projected onto the floor like a slide projector. So they lie on bumpy cave floors and never on him or on you.
- **Slower without new clips:** the dwarf body got one new knob, `swing_rate` in `src/player/dwarf_rig.gd`. It is normally 1, so normal play doesn't change. The King turns it up to rush to the top of the wind-up, down to almost 0 to hold, then sets it for the blow.
- **Test:** `tests/test_iron_king_brain.gd` checks:
  - every attack warns long enough and holds
  - the blow lands after the warning
  - the phases change at 60% and 25%
  - rage is faster but never too fast
  - the floor shape matches exactly who gets hit
- **Moves test:** `-- ironking` runs through all 3 phases. A sign shows each attack's name, and a message says "HIT!" or "Missed you!".

## Mistakes and hurdles
- **My first commit took other chats' work with it.** I ran `git commit --` with no file names while other chats had files waiting to be committed (22 files, cave work). I undid it with `git reset --soft`, then made the commit with only my FEEDBACK line using a private, temporary index. Lesson: never `git commit` without naming my files when other chats have staged work.
- **"Cannot infer the type"** errors in the brain: Godot couldn't guess two number types. Fixed by writing `: float`.
- **One test expected the wrong number.** The charge's lane is 8 m long (7 m of running plus 1 m past you), so its middle is at 4 m, not 3.5 m. The code was right, and I fixed the test.
- **The glow lights disappeared** (2,892 "freed object" errors). Swapping weapons throws away everything in his hands, and that included the lights. Now the lights belong to him, and the game moves them to his hands every frame.
- **"Parent node is busy"** when adding the lights while he was still being built. Fixed by adding them a moment later (`call_deferred`).
- **The weapon glow was much too bright:** it washed his hands and beard out to white in the robot pictures. Brought it down from 4.5 to 2.2.
- **The robot picture tool crashed the game once**: it copied the screen while the screen was still being drawn. It now waits until the picture is finished (`frame_post_draw`).
- **A background search hung** and had to be stopped.

## Left
- The owner plays it and says if the warnings are clear and the speed feels right.
- Real damage to players through MonsterManager, his health bar, and co-op messages (the orders are ready for it).
- His hall (sunken throne room) and the skeleton army.
