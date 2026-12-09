# Chain Warden: the skeleton try (F1305, round 3 → round 4)

**What we did.** The owner's round-3 notes picked "a tall forge skeleton" for the Chain Warden. Claude made the
skeleton's bones longer, like a person's, only for him, wrote out where every bone sat, and built a skeleton model by
script in Blender: soot-black bones, an ember in the ribs and eyes, a thin hood, a short torn cape, and iron bands with
a real chain wound round the right forearm. It took three rounds of pictures.

**Owner's verdict:** "really bad". The bones were far too thin, and he should wear clothes. New plan (round 4): keep the
old dwarf Warden and his outfit, but give him a thin ragged hood, a dented iron forge mask with glowing eye slits, a
height of about 1.25x a dwarf, no white apron, a real chain coil, chains and padlocks, a ring of keys, an iron shoulder
plate, and burn marks and patches. Everything from the skeleton try was taken back out (code, model, bone picture,
helper tool). The game is the same as before this chat.

**Mistakes and hurdles:**
- **Claude built a whole new look before showing the owner a quick sketch.** A 3-pose picture or a ChatGPT concept of
  "tall skeleton" first would have caught "too thin, needs clothes" before hours of building. Lesson: when a creature
  changes its whole kind of body, show a quick picture first.
- **The bones were human-thin.** Even made 1.35x thicker, they read as sticks from 10 m away. Our style is chunky:
  thin parts disappear in dark dungeons.
- **The first soot-bone picture was so black** it would have vanished in the dark. It was made lighter (then dropped).
- **The ribs looked like a coiled spring** in round 1 (flat rings) and only read as ribs once they sloped down steeply.
- **The first chain coil was a fat sausage** (big links facing every way). It worked once each link's long side ran
  along the chain and the links tipped +45 and -45 degrees in turn. Keep this way for the new coil.
- **Claude overwrote the build script with the skeleton one.** git showed it as changed, so it looked like unsaved work
  had been lost. It was got back from the chat's history and turned out to be the same as git's copy (the change git
  showed was only the line endings), so nothing was lost. Before overwriting, check `git diff` of the file.
- **A search over the whole folder timed out** (the folder is huge); searching only src/, tools/ and tests/ worked.
- **The review pictures:** opening them with a command didn't show up for the owner. Copying them to a Desktop folder
  worked once the owner pasted a screenshot.
