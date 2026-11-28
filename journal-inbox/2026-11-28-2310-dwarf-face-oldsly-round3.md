# Dwarf face 3 (old sly one), round 3 (F737)

**What we did:** the owner looked at round 2 and asked for 4 things. Each one changed:
- **Stubble dots** were white on pink skin, so you could hardly see them. Now they are dark brown-black dots.
- **Ears** still looked strange from behind. They are now 22% smaller (every part of the ear shrinks together).
- **Eye paint:** the owner drew what they wanted: "simpler, but spikes". It is now one clean dark band over each eye.
  Its lower edge ends in 4 sharp spikes down the cheek, and the edge only wobbles a little so it looks hand-painted.
- **Black spots in the moustache:** I added a flat filler lock under each half of the moustache, so skin no longer shows
  through the gap under the nose. I also switched off the painted ink lines and the crack shading on the moustache and
  beard front. The shadow colour in the deep cracks between hair locks is lighter for this face only (`ao_dark`).

**Mistakes and hurdles:**
- **Copied half the file by mistake.** My text-replace script looked for the line `if FACE.get("stubble"):`. That line
  is in the file twice: once in the shaping part and once in the paint part. The script found the first one, which comes
  *before* the eye paint, so it pasted a copy of about 450 lines. The diff count (+462 lines) gave it away. I put the
  file back with `git checkout` (it had nothing else uncommitted) and redid the edit. This time the script checked that
  the end of the cut comes after the start and is less than 3000 characters away.
- **Windows line endings:** Python on Windows wrote the file with Windows line endings. I switched it back to plain ones.
- **Some thin dark slits are left** in the moustache's lower left (seen close up from the side). Lightening the paint
  barely changed them, so they are probably real narrow gaps between locks, not paint. I stopped after 2 review rounds,
  as the rule says, and asked the owner.
