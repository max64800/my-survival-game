# Chain Warden round 5 (F1315), Dec 10

## What the owner said
The chain jigs, then goes straight "out of the blue" on both swings, and should swing far to the other side before relaxing.
There's a hole in the top of the hood. The mask is too square. The hood should sway like the shoulder cape, and it's
too bland (use the red dress's diamond pattern). The legs poke through the red skirt when he walks.

## What we did
- **Chain swing (3D page):** during the wind-up the chain is now dragged round along the floor. When he swings, the pull
  gets stronger over about 0.3 seconds instead of all at once, so the chain tightens instead of snapping straight.
  Afterwards it keeps going far to his other side (about 105-125 degrees round) and then settles there.
- **Hood:** a small tip ring and closed front edges near the top fill the hole. The hood got the same diamond quilting
  as the dress, and so did the hood tail. The hood is now its own part with a spring (like the cape), so it sways when he walks and swings.
- **Mask:** egg-shaped. Narrower at the jaw, widest at the eyes, with a domed top. The brow band was moved in to sit on it.
- **Skirt:** the front hem is lifted and the bottom made wider, so the knee guards stay inside it.

## Mistakes and hurdles
- My first check of "do the legs poke out of the skirt" grouped the skirt's points by height. The skirt only has 4 rows
  of points, so the numbers were nonsense. Fixed by shooting rays out from his middle and seeing whether the leg is
  past the skirt (the "raycast" check). It found the knee guards 7 cm outside; now it's 0.
- I put a `//` comment in the middle of a one-line piece of page code. Everything after it on that line became a comment,
  and the page broke ("Unexpected end of input"). Fixed with a `/* */` comment.
- The browser tab I tested in got closed, so I opened a new one and had to repack the model file for it.
- Rounding the mask made it touch the nose bar in 2 spots (the shimmer check found it). The nose bar is now sunk 4 mm
  into the mask so they're joined.
- The first "rounder" mask (a softer corner setting) still looked square from the front, because its sides went straight
  up and down like a can. Tapering it top and bottom (egg shape) fixed the look.
