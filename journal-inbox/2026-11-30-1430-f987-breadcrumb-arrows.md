## Nov 30, 2026: Breadcrumbs point the way and dim once found (F987, F752 part 2)

**What we did.** The owner answered four questions about the breadcrumbs: a mix of runes and crystals, about every
40 m, along the whole path, **dim once found**, and an **arrow that points the way**. Another chat had already built
the first part (F752: the runes and crystals). This chat added the last two:

- Every rune is now an arrow (5 of our own arrow runes, all straight chisel cuts). The crystal's carved ring got
  an arrowhead cut just outside it.
- When the world is made, each breadcrumb works out how far it is along the path to every place, and which way to
  walk for each one. Think of it like water running downhill: from each place, a "distance number" spreads out
  along the path, and the arrow follows the number going down for 6 m. So it points along the path, never through rock.
- In the game, each arrow turns toward the nearest place nobody in the group has found yet, and glows bright.
  Once every place it leads to is found, it turns toward the nearest place and glows at about a third of its brightness.
  It updates whenever someone finds a place (the same moment the wayposts update).
- Two new automatic tests: the arrows lead to real places, run along the path, lie flat on their rock and don't point
  backwards; and "nearest not-found wins, all found = dim" works, also on the built breadcrumbs.
- The beacon robot (`crumbs` mode) now says "should point LEFT/RIGHT" for each picture, so a picture can be checked.

**Mistakes and hurdles (including Claude's).**
1. **Two chats on one job.** This chat was told to do F752 and asked the owner the questions, then found the other
   chat's unsaved work on the same thing. Claude stopped, messaged every open chat (it couldn't tell which one it
   was), and the owner chose "wait, then add the extras on top". The other chat saved its work about an hour later,
   so nothing clashed. The extras got their own number (F987), because F752 was already marked done.
2. **One arrow pointing back.** On one rune the path ran straight into its wall, so "along the wall" had no clear
   direction and the arrow picked one at random (it pointed backwards). Fixed: it now picks the side nearer the way to go.
3. **Is the picture's right side the wall's right side?** You can't tell that from code alone. The robot's pictures
   showed rune 16 pointing left as it should, so it is.
4. `git pull` refused to run (other chats' unsaved changes in the folder). Nothing was pushed or stashed. The work
   was saved through a private index as usual.
