## 2026-12-13 23:10 · F1362 Foreman round 4: left hand from underneath, one fixed spot, right elbow in the whirl

**Owner's notes (two marked-up pictures).** "He's grabbing it from the top, he needs to grab it from the bottom with
his left hand" (turned 180). "When he spins, his left arm should be in the same position, right now it moves closer
to his right arm." "His right arm is weird when he spins." "His left arm is sliding towards his right arm when it
shouldn't, on every hit."

**What we did** (all in `_left_hand_on_haft`, `kaykit_miners.py`).
- **Grip from underneath.** The left palm is now set to face the opposite way to the right palm: right hand over
  the handle, left hand under it (like holding a shovel or a heavy pick). It may turn up to 50 degrees either side
  of "dead opposite" to keep the wrist straight.
- **No sliding.** Round 3's sliding hand is gone. The left hand holds one spot, 42 cm above the right hand, in
  every frame of Pick Crack, Pick Whirl and the two-handed stand. Where the arm can't reach, the right hand comes
  in a little instead (at most 17 cm in the chop).
- **Right elbow in the whirl.** The arm solver left the elbow wherever the pack's one-handed pose had it. Now the
  elbow is told where to point (down and out to his right). The two-handed carry also moved a bit: right hand
  further out by his right hip, the handle lying more across his body, so both arms have room.

**Mistakes and hurdles (Claude's own).**
1. *Round 3 let the computer pick "least wrist bend" for the grip side*, and it picked overhand. Which side a hand
   holds from is a look, not a number: it has to be set on purpose.
2. *Round 3's sliding hand* was my shortcut for "the arm can't reach". The owner saw it at once in every hit. A hand
   on a tool stays where it is.
3. *First try this round bent the wrist 89-178 degrees:* with the palms opposite, the thumbs point opposite ways
   along the handle too, so the hand had to be flipped end for end. Then exact "dead opposite" still gave 48-85
   degrees; allowing a 50-degree turn brought it to 10-67 (chop), 2-43 (whirl), 16-19 (stand).
4. *My first close-up renders were too tight to read;* a wider set from his other side showed the grip.

**Checks.** Build: pass. Grip 0.00 m from its spot in every frame of all three moves. Model check: pass.
`test_skeleton_miners`: 19 checks, 0 failed. Page republished. NOT checked in motion by me: the pictures are single
frames, so the owner's eye on the moving whirl is the real test.
