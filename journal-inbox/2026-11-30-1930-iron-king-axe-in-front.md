## 2026-11-30 — Iron King: dark crown after the change, axe handle in front of his chest (F981, page v9)

**What the owner said about page v8:**
1. At the end of the change to the greataxe, the axe head and crown still change colour.
2. The Axe Chop and Axe Spin still go through his body.
3. At the change to the sword, the crown, the beard rings and the sword change colour.

**What we did:**
- **Colour (1 + 3):** during the ghost change the page makes every piece see-through, then solid again. The 3D drawer
  (three.js) keeps a ready-made "paint recipe" (shader) for each material. Switching see-through on or off needs a
  new recipe, but the page never asked for one. So at the end the shiny iron pieces were still drawn with the
  see-through recipe, which looks pale mint. Fix: when see-through changes, the page now sets `needsUpdate`, so the
  recipe is rebuilt. Checked in the browser at 1.9 / 2.3 / 2.95 s of both changes: crown, rings, axe head and sword stay dark.
- **Axe in his body (2):** the King's Guard keep-out fix from v8 moved the axe head, but his fists still held the handle
  against his chest, so the handle went through his breastplate and beard. New in `src/combat/iron_king_arms.gd`:
  `_haft_out` checks how far each fist is in front of his chest, and `_reach` (a two-bone arm reach, like a person
  stretching their arm to a spot) pushes the fists forward to 0.37 m (x his size 2). The elbow keeps bending the same way.
  Now the handle passes in front of his plate and beard in the Chop and the Spin.
- Re-recorded the page (v9) and published it.

**Checks:** `ironhits` robots: every blow hits (bash, slam, charge, chop, spin, slash, lunge, rush).
`test_iron_king_brain`: all passed.

**Hurdles and mistakes (Claude):**
- My first browser checks hit an **old test server** still on port 8765 (an earlier copy with only 2 attacks), so the
  page looked unchanged. Fix: used new ports (8791–8793). The old server (started 5:46 PM) is still running: closing it
  was blocked by a safety check, so the owner can close it (or it goes away on restart).
- The Chrome test tabs kept closing on their own ("No page found"); I reopened them each time.
- The first load after starting a server sometimes said "connection refused"; trying again worked.
- `git pull` failed with a merge error because other chats have local commits; `sync.sh` handles the push.
