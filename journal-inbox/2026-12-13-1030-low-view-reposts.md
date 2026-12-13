## 2026-12-13: Take down and repost low-view Shorts

**What we did**
- New owner rule: a Short that is 48+ hours old with under 100 views gets taken down and reposted.
- Checked views on YouTube, TikTok and Instagram:
  - Instagram: every game reel had 100+ views.
  - 6 posts were 48+ hours old and under 100 views:
    - YouTube: tower rebuild, frozen in stone, crossbows.
    - TikTok: tower rebuild, first game vs now, Return to Moria.
  - 4 more YouTube Shorts were under 100 but not yet 48 hours old: skill trees, bad at building, and "healing stops", which was uploaded twice by mistake.
- Owner chose:
  - Delete each low post and repost it with a **new caption**.
  - Repost from **Dec 22** on, the day after the Dec 15–21 schedule.
  - Also do the 4 younger ones once they pass 48 hours.
- Scheduled 9 reposts, all with new hook captions:
  - YouTube: Dec 22 at 12 AM, 6 AM and 6 PM; Dec 23 at 6 AM, 12 PM and 6 PM.
  - TikTok: Dec 22 at 12 AM and 12 PM; Dec 23 at 12 AM.
- Deleted the 6 old posts that were past 48 hours, each only after its repost was scheduled.
- Timers in this chat delete the other 4 YouTube posts at 12 PM, 6 PM and 9 PM today.

**Hurdles and fixes**
- **The Episode 1 Short files weren't on the PC.**
  - YouTube showed the original upload names (e.g. `06-tower-rebuilds.mp4`), but no copy existed in the folders.
  - Probably made on the other computer.
- **Chrome's "Download" button did nothing.**
  - The browser Claude controls doesn't save downloads.
  - Fix: downloaded the owner's own public Shorts with yt-dlp at full 1080×1920 into `video/out/reposts/` (not in git).
- **YouTube only shows the date, not the time.**
  - "Dec 11" didn't tell us whether a Short was really 48 hours old.
  - Fix: read the exact publish time from each watch page. Three Dec 11 Shorts were only 40–46 hours old, so they wait.
- **The TikTok delete check failed once.**
  - TikTok writes "12:00 AM" with a special narrow space, so the check that confirms the right post didn't match.
  - Fix: check the date and hour only.
- Every delete script checks the post's title before deleting, so the wrong post can't be removed.
