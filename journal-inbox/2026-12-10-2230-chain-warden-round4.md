## 2026-12-10 — Chain Warden round 4: elbows, chain in front, moving cloth, long links (F1315)

**What we did**
- **Owner's notes on round 3:**
  - no elbow bend when he walks
  - on left/right swings the chain isn't in front of him
  - the hood and shoulder cloth are "too static and bland"
  - (later) the chain links are round and should be long ("prolonged")
- **Walk elbows (3D page):** both elbows now stay bent. Each one bends more as its arm swings forward, like a heavy man pumping his arms.
- **Chain in front during swings (3D page):** during the swing, the chain is pulled out into a nearly straight line from his fist. The far end trails a little behind the swing, and gravity is turned down while it flies. Before the swing, its direction is held within ~75° of straight ahead, so it never whips round behind him.
- **Moving cloth (page + model):**
  - **Model:** the cape and a new hood tail are now their own movable parts (`g_cape`, `g_hoodtail`).
  - **Page:** each part hangs on a soft spring. Walking, leaning, turning and ducking push it, so it sways, lags and settles.
- **More cloth detail (model):**
  - The hood got deeper, more uneven folds, a raggeder hem and two patches.
  - A hood tail hangs down his back.
  - A new torn leather shoulder mantle lies over the cape. It follows the cape's folds and has a dagged hem, a seam, scratches and a patch.
  - 125 pieces, 0 shimmers.
- **Long chain links:** the game's link (`chain_warden_hook.py`) was a round ring. Now it is a long oval, 11 x 7 cm: the ring's two halves are pulled apart, so the sides run straight and the bar keeps its thickness. The game's link spacing (`warden_chain.gd SPACING`) went from 5.2 to 7.4 cm to match. The page works its spacing out by itself.

**Mistakes and hurdles**
- **Edit scripts failed twice:** once on wrong tab indentation, once on a line that wasn't there. The checks inside the scripts stopped them before anything was written, so nothing broke.
- **Part tags overwritten:** I tagged the cape pieces inside the body block, but `ck.part()` re-tags everything made in its block when the block ends. Fix: tag them in `build()`, after the block.
- **Hood brim looked like a witch hat (build 4):** a shoulder ring added to the hood stuck straight out. Fix: removed it and built a separate thin mantle that follows the cape instead.
- **Chain swung the wrong way:** the chain's lag pushed the far end *ahead* of the swing (wrong sign), and during the wind-up the chain flew behind him. Fixes: flipped the sign, and kept the chain's direction in front of him.
- **Two small slips:** I used a camera view name that doesn't exist (`'3/4'`; the real one is `'three'`). I also took one back-view screenshot too close to see much.

**Left for the owner:** look at the page. The small chain across his chest is still a slightly round oval; making it longer means another 9-minute build. Game integration comes after the OK.
