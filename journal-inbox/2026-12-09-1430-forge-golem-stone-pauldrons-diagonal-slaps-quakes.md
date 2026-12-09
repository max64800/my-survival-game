# Dec 9 — Forge Golem round 6: stone pauldron shoulders, diagonal slaps, earthquake slam (F1305)

## What the owner said
1. "You just put an armour on the shoulders. The shoulder should look like an armour." The iron cap sat on top of a
   round boulder, so it still read as a blob wearing a hat.
2. The haymakers swing at head level. They should chop down at 45 degrees toward the other leg, and be faster.
3. The two-fist slam should make many earthquake zones and waves that hurt the player, not just one ring.

## What we did
- **Shoulders:** the round shoulder boulder is now a small hidden core. The shoulder you see is a carved-stone
  pauldron built from three pieces stacked like roof tiles: a boxy dome on top, then two plate bands below it, each a
  bit wider than the one above. The lowest band has a thick raised lip and iron rivets. It's the same shell maker
  as before, but now it builds one band at a time (start angle, end angle, how far it sticks out).
- **Haymakers:** a new wind-up has the fist high up and out over the shoulder. Then the arm chops down across the
  body and ends low in front of the other leg, with the fist turning into the hit. The hit takes 0.2 s, and the
  whole move takes 2.7 s (it was 4.2 s).
- **Slam:** the fists now stay down longer. One slam sends out three rings to jump, one after another, plus six
  quake zones around the golem. Each zone glows and flickers as a warning, then bursts with flying stones, dust and
  a small ring. The zones burst one after another.
- The page got a test helper, `golemRun(move, time)`. It fast-forwards a move *with* its effects, so the quake can
  be frozen and checked in a screenshot.

## Mistakes and hurdles
- **Pauldrons too big at first:** they looked like giant mushroom hats covering half the golem. The lower bands
  each stuck out further, and that added up. Fix: a smaller dome (radii 0.47/0.45/0.43 instead of 0.56/0.54/0.50)
  and smaller steps between bands.
- **Shimmer, 4 spots:** the hidden core's flat top touched the inside of the dome. Fix: lowered the core 2 cm, and
  the shimmer count went back to 0.
- **The quake couldn't be checked by playing it:** the test browser tab was in the background, so its animation
  clock didn't run. The screenshot still showed the wind-up after 3 seconds of waiting. Fix: the `golemRun` helper
  above, which runs the frames by hand.
