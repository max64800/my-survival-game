## 2026-12-13 23:45 · F1362 Foreman round 5: the left hand is REALLY on the handle now; whirl level and wider

**Owner's notes (three marked-up pictures).** "His left hand is still outside of the pick when he swings, especially
when it comes down." "When he swirls, he has his right arm very close to his chest. We can extend it a little bit...
that way we can increase the range." "Lower the pick when he swirls so it's parallel to the ground."

**What we did.**
- **The real cause of the loose hand.** In its two-handed moves the animation pack MOVES the weapon inside the
  right hand (the "hand slot" bone has its own keys). My code worked out where the handle is from the slot's
  resting spot, so it put the left hand where the handle would be if the pick never shifted: up to 19 cm wrong in
  the chop. My own check used the same wrong sum, so it happily said "0.00 m". Now the code reads the slot's true
  place in every frame.
- **A check that can't fool itself.** New habit: open the FINISHED game file and measure the left grip against the
  pick's real bone, frame by frame. Before: 0.03-0.19 m off (chop), 0.07 m off and 12 cm slid (whirl). After: 0.00 m
  at the fixed 42 cm spot in every frame of Pick Crack, Pick Whirl and the stand.
- **Whirl.** Right hand now 48 cm in front of him (was 24), so the pick's head reaches further; the handle lies
  level with the ground. Both hands keep their spacing.
- The grip step now runs last in the build, right before saving, so nothing after it can move the hands apart.

**Mistakes and hurdles (Claude's own).**
1. *Three rounds of "measured: 0.00 m" that were wrong.* The check and the code shared one assumption (the pick
   never moves in the hand). A check must measure the finished thing a different way than the code computes it.
2. I first suspected the build order and the exporter; printing the bones of the finished file showed the hand
   slot's own animation instead.

**Checks.** Build: pass. Finished file measured: 0.00 m in all three moves. Model check: pass.
`test_skeleton_miners`: 19 checks, 0 failed. Still frames looked at:
chop twice, whirl three times: both hands on, pick level in the whirl.
