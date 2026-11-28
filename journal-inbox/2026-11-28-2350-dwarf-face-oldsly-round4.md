# Dwarf face 3 (old sly one), round 4 (F737)

**What the owner asked:** take the black dots off the ears, make the ears smaller from behind ("too wide"), fix the dark
spot on the back braid, show the knots on the beard braid ("I can barely see them"), and make the beard look less
"low poly".

**What changed:**
- **Ears:** the stubble dots skip a small ball round each ear. The ears are 66% of their first size (round 3 had 78%).
  They also turn flatter against the head, so from behind they stick out less.
- **Braid knots:** in round 3 I took the dark lines off the whole lower face to clean the moustache, so the beard braid
  lost its lines too. That was my mistake. Now only the moustache stays clean. Both braids (beard and back) get full dark
  lines in their creases, so each knot shows.
- **Blocky beard:**
  - New face setting `max_grooves=1`: every hair lock gets at most 1 soft groove. Braid knots are not affected. On white
    hair, the 3 deep grooves read as black slits and sharp facets.
  - The game copy of the head now has 66,000 faces instead of 44,000 (`game_faces`).
- **The smile dimple and the nose-to-mouth wrinkle** no longer reach under the moustache.

**Hurdles:**
- A striped patch beside the nose, under it, didn't go away. It also shows in the no-paint (fast) build, so it is shape,
  not paint. Two tries failed:
  - sinking the moustache locks' starting ends 1 cm into the skin
  - removing the dimple wrinkle
  I stopped at the review limit and showed the owner.
- In my round-3 commit I added 7 journal-inbox notes from other chats by mistake. I removed them in the next commit
  (`git rm --cached`) and told the Emberdeep / Hammerfall chat.
