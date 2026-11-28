# Dwarf face 3 (old sly one), round 5 started (F737)

**What the owner asked:**
- Ears still too far from the head, and too big.
- The black spot on the back braid where it leaves the head is still there.
- More texture on the beard, the top crest and the sideburns.
- Fix the moustache slit.

**What I changed in the code** (`dwarf_head.py`, not built yet):
- Ears: 55% of their first size, centre moved in against the skull (`Hd(s*0.118, -0.036, -0.03)`), turned flatter.
- The moustache's lifted left side is lowered to match the right. Only the lifted side had the slit.
- All hair gets the braid-style dark lines: 45% strength on normal locks, 100% on the braids, 20% on the moustache.

**Hurdle:** Blender crashed twice with `EXCEPTION_ACCESS_VIOLATION`. The PC was out of memory because other chats had 5
test runs going at once. The game's model file was not touched; it is still round 4. I handed off to a new chat. The back
braid spot couldn't be seen from my review camera, and it still needs a straight-behind close-up.
