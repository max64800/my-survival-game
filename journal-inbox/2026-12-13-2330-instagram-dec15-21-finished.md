# Dec 13: Instagram Shorts for Dec 15–21 finished (26 of 26)

## What we did
- Picked up where the paused chat stopped: Instagram had 8 of 26 posts scheduled.
- Scheduled the other 18 (D08 through 090). Every one used the same 10-step loop with the saved scripts in
  `video/out/dec12/v3/ig_scripts/`: open, upload video, crop 9:16, add cover, type caption, pick the date, type the time, then check and schedule.
- Checked the Instagram "scheduled" calendar for both weeks. All 26 are there, with the right day, time and full caption.
- YouTube, TikTok and Instagram now all have the same 26 Shorts, Dec 15–21, four a day (12 AM, 6 AM, 12 PM, 6 PM, Dubai time).

## Mistakes and hurdles
- None new this time. The final check script (`ig_final.js`) refuses to press Schedule unless the caption, date and time
  all match the plan. That meant no post needed fixing afterwards. (On TikTok, captions saved cut short four times.)
- Facebook still shows "Unable to fetch crossposting metadata". Nothing gets sent to Facebook. This is harmless and expected.

## Lesson
- A check-before-you-click script is worth writing for any long, repetitive posting job. It turned 18 risky posts into 18 boring ones.
