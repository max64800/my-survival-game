## Dec 13 (PC): F1362 round 4, the Lost Miner rebuilt and put in the game

**What we did.** Worked through every item on the owner's round-3 list for the bone-by-bone Lost Miner
(`tools/asset_forge/builds/skeleton_body.py`, `kaykit_miners.py`):
- Darker bone and cloth, less blue.
- The old in-game eyes are back: small black holes with dark paint splats round them. The helmet was raised so you can see them.
- The helmet got dents, six raised seams with rivets, a bent brim with a rolled lip, and a real lamp.
- Chunkier arms, held 16° closer to the body. New bony hands with claws.
- A glowing lantern in his LEFT hand.
- Flat, tidy arm wraps (the loose rope tails are gone).
- A torn cloak and skirt with real holes. Boots with holes, with a toe bone poking out of one.
- A fat new beard braid (the old one was a thin zigzag).
- A new attack swing: the pick goes up over his left shoulder, comes down at the player's head, and finishes high on his right.

Review page updated, model checks clean, `test_skeleton_miners` passes, all 3 looks installed in the game.

**Mistakes and hurdles (and fixes):**
1. **A name clash crashed the face paint.** Inside `crack_skull` a new helper number was called `mid`. That name was already used for a colour,
   so it overwrote the colour and the program crashed. Fix: renamed it `bend`.
2. **A giant dark slab across his shoulders.** The cloak and skirt are pushed outward so they don't poke into the body. But the
   "body" they checked against also included the new lantern. In the T-pose the lantern hangs far out to the side, so the cloak stretched out to cover it.
   Fix: leave the lantern and the claws out of that check.
3. **The lamp glass was hidden.** The brass ring round the helmet lamp was made with a tool that puts a lid on both ends,
   so the lid covered the glass. Fix: build the ring as a closed tube (like a doughnut), with bigger glass.
4. **Blender's own arm-pointing tool (IK) slid the shoulder 30 cm.** The pack's arm bones aren't joined end to end, so Blender's tool moved
   the shoulder itself instead of only turning the arm. Baking it in other ways gave the same wrong result. Fix: wrote our own small
   solver. It turns the upper arm and forearm a little at a time until the hand reaches the spot, then swings the elbow down and out.
   The hand now follows the planned swing exactly.
5. **The eyes looked like black goggles.** The eye holes were so deep that the dark splat paint (which is painted from the side,
   like a sticker) smeared down the hole walls as black bars. The helmet brim also hid them. Fix: shallower, smaller holes, smaller splats,
   and the helmet moved up.
6. **Shimmer on the helmet** (two surfaces in the same place flicker in the game). Moving the helmet up put the iron band level with the brim,
   and the raised seams ran under the band. Fix: band lifted 1.2 cm above the brim and pushed out a bit, seams start above it. The model check found these;
   it took 3 tries to find the exact two parts (a small probe script that lists the faces near the spot helped).
7. **Thought the body spun round in the swing**: in the picture strip his back showed. A measurement showed the body only turns about 20°.
   He leans forward hard (the pack's chop already does), so from that camera you saw the top of the helmet. No change needed.

**Left:** the owner's verdict on round 4, then the Foreman, the Tunnel Rat and the Vault Captain on the new body.
