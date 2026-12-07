## 2026-12-07 — 17 gameplay Shorts scheduled between the edited ones

**What we did**
- Made a cover for each of the 17 gameplay Shorts (`video/out/ep01-shorts-dec07/`): a frame from the video with two lines of hook text (white + yellow) over the burned-in subtitle.
- Scheduled all 17 on YouTube, TikTok and Instagram (Sober Gaming), Dec 8 – Dec 14 (Dubai time), at 12 AM / 12 PM / 9 PM.
  They sit between the 14 edited Shorts (063-076), so most days now get 4 posts.
- Caption = hook line, blank line, `#gamedev #claudeai #vibecoding #indiegame` (TikTok: one line).

**Mistakes and hurdles (and fixes)**
- YouTube Short 08: the cover didn't stick during the upload. Fixed afterwards on its edit page.
- YouTube Short 12: the first upload stopped halfway ("Processing abandoned"). Uploaded it again; the broken copy is still there for the owner to delete.
- TikTok: Claude sometimes read the page before it had finished loading, so the buttons it needed weren't found. Fixed by waiting in a loop until the "Select video" button shows up.
- TikTok Short 15: a "Continue to post?" popup came up (TikTok was still checking the video) and Claude's in-page clicks didn't reach it. Fixed by clicking "Post now" with the real click tool. It stayed scheduled for Dec 12, 12 PM.
- TikTok's list only loads more rows as you scroll, so one full check of all scheduled posts didn't work. Claude trusted each upload's own "scheduled" result instead.

**Still open for the owner**
- Delete the broken "Processing abandoned" copy of Short 12 on YouTube.
- OK the devlog's title and thumbnail (https://youtu.be/UhBdTFJKWyI).
