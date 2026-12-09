# Forge Golem round 10: ankles, lumpier arms and legs, softer shoulder underside (F1305)

**What the owner said:** the two-fist slam is "really good". The underside of the shoulder rims was too flat, the
feet still went under the ground when he stepped, the knees could bend more, and the arm and leg edges were too
straight.

**What we did**
- **Feet (the real cause this time):** I measured the lowest foot point frame by frame on a local copy of the page.
  The feet dipped up to 36 cm into the floor. My fix from the last round lifted the "hips" group, but the legs
  don't hang from the hips. They hang straight from the model, so only the body went up and the legs stayed put.
  Now the legs lift together with the body.
- That showed a second problem: each foot was glued stiff to its shin, so every knee bend tipped the toes down and
  the whole golem bobbed up 37 cm. The model now has **ankles**: the foot and toes are their own piece
  (`g_foot_l/r`) hanging on the shin, and the page turns each foot back by the hip + knee angle so it stays flat.
  The bob is now about 4 cm and no foot goes below the floor at any point in the walk.
- Knees bend more (1.05 instead of 0.75) and the legs swing a little further.
- **Shoulder underside:** three round stones (back, front, outside) tuck up into each riveted rim and slope down
  into the arm, so the flat shelf curves away.
- **Straight lines:** a swelling stone on the outside of each forearm and a smaller one up the inside; every leg
  stone leans a little its own way; lumps on the outside of the thigh and knee and the inside of the calf.
- SHIMMER_COUNT stayed 0.

**Mistakes and hurdles**
- My own: last round I said the feet were fixed without measuring the legs themselves. I only checked that the
  code looked right. Lesson: measure the thing the owner sees, not the thing the code moves.
- The first measurement after the leg fix jumped around: the leg positions were read one frame late because only
  the hips' part of the model was refreshed before measuring. Refreshing the whole model fixed it.
