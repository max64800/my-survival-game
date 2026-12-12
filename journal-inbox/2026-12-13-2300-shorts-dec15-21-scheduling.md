## 2026-12-13: 26 Shorts scheduled for Dec 15–21 (YouTube + TikTok done, Instagram 8 of 26, paused)

**What we did**
- Made a ChatGPT cover for each of the 14 new Shorts (077–090) and the 12 Devlog #2 Shorts (D01–D12).
- Mixed them, taking turns, 4 a day at 12 AM / 6 AM / 12 PM / 6 PM Dubai time, Dec 15 to Dec 21 6 AM.
- Captions are a hook with a question, a blank line, then hashtags.
- YouTube: all 26 scheduled with their covers. TikTok: all 26 scheduled.
- Instagram: 8 of 26 are done (Dec 15 and Dec 16). The owner paused here; we continue tomorrow.
- The Instagram steps are now small scripts, kept in `video/out/dec12/v3/ig_scripts/` (not in git).

**Mistakes and hurdles (and fixes)**
- **TikTok cut captions short.** Four posts (083, 088, 089, D03) saved half a caption, even though the text box on screen looked right.
  - TikTok's saved copy was behind what the screen showed.
  - Scheduled TikTok posts can't be edited, only deleted, so Claude deleted the 4 and uploaded them again.
  - Fix: after typing, press End, type "x", then Backspace. This "nudge" makes TikTok save the whole text.
  - Lesson: check the saved list, not just the text box.
- **TikTok and YouTube refused file uploads on their buttons.** Fix: show the hidden file box on the page and upload into that.
- **Rescheduling YouTube videos:** the calendar shows the month as "DEC 2026", not "December 2026", so the script didn't find the day. Fixed the match.
- **One YouTube script returned nothing (D10).** Opening the video showed it was scheduled correctly, so nothing was wrong.
- **Instagram:** the earlier chats' scripts were gone, so they were rebuilt.
  - The time boxes take real key presses. Tab moves from hours to minutes to AM/PM.
  - The cover picture now works without the extra "file changed" signal.

**Still open**
- Instagram: 18 posts left (Dec 17 to Dec 21).
- Then check Instagram's scheduled list, and tell the owner the small extras.
