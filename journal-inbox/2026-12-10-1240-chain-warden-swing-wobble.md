## 2026-12-10 — Chain Warden: page "not opening" + swing wobble fixed (F1315 round 5b)

**What we did**
- The owner said the Chain Warden page wouldn't open. The page itself was fine: two older tabs were stuck on a blank
  screen while loading the big model (~50 MB). A fresh tab loaded it with no errors.
- Owner's note: during the swings the chain "shakes and jigs, back and forth". Asked to tick through frames.
- Added a frame-step test helper (`cwStep`, `cwPts`, `cwSw`) and counted how often chain points flip direction
  frame to frame. Before: 184 flips (right swing) and 324 (left swing), the hook end jumping up to 0.47 m in one frame.
- Cause: during a swing every chain point is pulled toward a target line like a stiff spring. The pull added speed
  but nothing took it away, so the far end overshot and sprang back about 6 times a second (a 1 m wobble).
- Fix (`ropeStep` in journey/3d/chain_warden/index.html): the pull now also moves each point's "last spot", so it adds
  no bounce, plus a little extra slowing while the swing is on. After: 4 flips and 1 flip, full reach kept (4.1 m).
  Checked 6 still frames of the left swing: clean line, no wobble. Published version 1796906392-74a3.

**Mistakes and hurdles**
- The handoff prompt still had "<PASTE HERE>" instead of the owner's notes, so the first question had to be asked again.
- Grabbing frames with canvas.toDataURL gave blank pictures (the 3D canvas doesn't keep its picture); used real
  screenshots instead.
- Hook throw and missed throw still show direction flips, but those are the planned pulls and the hook bounce; left alone.
