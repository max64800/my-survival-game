# Demo plan: Steam Next Fest (F311)

Written Dec 7, 2026. Owner's choices (Dec 7): demo = start + 3 dungeons; ends at the 3rd dungeon or after 90 minutes;
co-op up to 4 on. Which fest: **not decided**: the owner wants 5,000 wishlists first (under 1,000 on Dec 7).

## 1. Which fest (decide on Jan 5)
- **February fest** (Feb 22 - Mar 1, 2027): sign up by **Jan 10**, demo checked by Steam by **Jan 18**.
- **June fest** (2027): dates and sign-up deadline are on Steamworks; check them in January.
- Wishlists were under 1,000 on Dec 7, so 5,000 by Jan 5 is unlikely. **Build the demo on the February timeline
  anyway.** A finished demo is the best way to get wishlists, whichever fest we pick.
- 👤 Jan 5: look at Steamworks > Wishlists. 5,000 or close → sign up for February. Far below → June; then think about
  releasing the demo early to grow wishlists (check Steam's Next Fest rules on demos that are already out first).

## 2. What the demo has
| | In the demo | Locked |
|---|---|---|
| Zone | Zone 1: the starting caves and the caves round them | Zone 2 (already off for new worlds, F1152) |
| Dungeons | **Moss Gate, Lamp Tunnel, Pell's Dig** (dungeons 1-3) | Dungeons 4-12: entrance sealed, sign "In the full game" |
| Ruins | The ruins in the demo area (rebuild with the hammer) | none extra (ruins are not the end) |
| Systems | digging, crafting, building, skills, map, rune shrines near the start | Kingdom Door quest past the demo dungeons |
| Co-op | Steam friends, up to 4 (host's world) | |
| Saves | a separate demo world folder | demo worlds do **not** carry into the full game (simpler, no old-save risk) |

**The end:** whichever comes first:
1. The 3rd dungeon (Pell's Dig) is beaten, or
2. 90 minutes of play in that world (the host's clock; saved with the world).

Then a "Thanks for playing! Wishlist Dwarves Never Fall" screen with a button that opens the Steam store page
(Steam overlay). After it, the end-point case lets you keep exploring the demo area; the 90-minute case returns to
the menu.

## 3. What has to be built (Claude)
1. **Demo switch:** a second export preset "Windows Demo" with the custom feature `demo`; the game checks
   `OS.has_feature("demo")`. Steam gives a demo its **own App ID**: the game uses it when `demo` is on
   (`src/net/session.gd: STEAM_APP_ID`).
2. **Locked dungeons 4-12:** sealed doors + sign, only in the demo (`src/world/dungeon_list.gd` order).
3. **End screen + 90-minute clock** (saved with the world, host decides, everyone sees it: co-op ready).
4. **Smaller download:** the full build is 4.5 GB. The demo preset leaves out what the demo never loads (concept
   pictures, dungeons 4-12 models if they're separate) → aim for under 3 GB.
5. Export from a **clean commit** (a fresh copy of the repo), never from the shared folder: another chat's unsaved
   work otherwise ends up inside the build (seen Dec 7).

## 4. Fix first (from FEEDBACK.md, Dec 7)
**Must fix (a new player would hit it in the first hour):**
- Game can hard-crash during a dungeon fight ("Claude noticed", needs the owner's OK to fix)
- F417 FPS still dips to 9-13 at times (said 4×)
- F1146 loading freezes at its end; F309 loading takes ~215 s on the Mac
- F1157 mini-boss beetle next to the start; F1152 check zone 2 / black void is gone in new worlds
- F103 how to get a sword/shield; F108 where to dig after the first cavern
- F347 friends can't join a big world over Steam; F348 rejoining friend gets someone else's dwarf/bag
- F1177 only 6 of 12 dungeons appear (the demo needs dungeons 1-3 every time)

**Should fix (very visible in the first hour):** F1151 copper/tin look (owner: top priority), F1153 + F1154 rune
shrines, F1155 stairs hop, F1156 spider at the start, F1158 cut-off ledges, F1160 bat hit sound, F1170 map legend +
arrow, F1129 Kingdom Door start, F1135 loading pictures, F280 sword swing squashes the head.

**Not for the demo:** new features (F756: feature freeze for the demo build), zone 2, music/voice (F738, F739), the
other 39 open ideas.

## 5. Checklist
👤 = owner, 🤖 = Claude. Each week ends with an owner play test.

| When | What |
|---|---|
| **Dec 7-13** | 🤖 demo switch, locked dungeons 4-12, end screen + 90-min clock. 🤖 dungeon-fight crash (after OK), F1157, F1152 check. 👤 Steamworks: create the **demo app** (gives the demo App ID) |
| **Dec 14-20** | 🤖 F417 FPS dips, F1146 + F309 loading, F103, F108, F1177. 🤖 robot run through dungeons 1-3 start to end |
| **Dec 21-27** | 🤖👤 co-op: F347 + F348 tested with **2 PCs and 2 Steam accounts**. 🤖 "should fix" list |
| **Dec 28 - Jan 3** | 👤 full demo play test: solo once, co-op once (with a friend). 🤖 fixes from it. 🤖 demo download size |
| **Jan 4** | 👤 run the demo on a **second PC** (a weaker one if possible; finishes F757 and checks F308's minimum) |
| **Jan 5** | 👤 **decide: February or June** (wishlists) |
| **Jan 6-9** | 🤖 demo build from a clean commit, upload to Steam (SteamPipe). 👤 demo store page text + screenshots. 👤 if February: **sign up for Next Fest** (don't wait for the 10th) |
| **Jan 10** | ⛔ Next Fest sign-up deadline |
| **Jan 11-13** | 👤 send the demo to Steam for review (gives a few days in case they ask for changes) |
| **Jan 18** | ⛔ demo must be checked by Steam |
| Jan 19 - Feb 21 | trailer, press/streamer keys, small fixes only. Fest: Feb 22 - Mar 1, a quick patch ready during it |

If June is chosen on Jan 5: keep the same order, aim the demo at late January anyway, and use the extra months for
polish and the "should fix" list.
