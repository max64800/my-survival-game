## 2026-12-03: smoother caves to walk through (F1120)

**What the owner asked:** "Some caves are still hard to walk through: make them smoother" (Dec 2 play test).

**What we did (layout 24, old saves keep their caves):**
- **Measured first.** A probe robot walked every floor spot a dwarf can reach on seed 42 and checked, in 0.5 m steps,
  where he'd meet a ledge too tall to step up (more than 0.64 m: he steps up 0.5 m and walks slopes up to 52°).
  Tunnel floors: 1 spot in 5 had such a ledge. Cavern floors: about 1 in 11. The old path (already smoothed, F990)
  and the mineshafts: about 1 in 50.
- **Why:** the "broken rock" look (flat slab tiles with sudden height jumps between them, 1 m rock layers stepping in
  and out, sharp facets) was pressed into the floors as hard as into the walls. Caverns had a small guard for part of
  it; tunnels had none.
- **The fix: worn floors.** On every tunnel and cavern floor, the step-making rock is worn down to a quarter. It fades
  back in from 1 m up the wall, so walls and ceilings stay just as sharp (F109 "too round" must not come back). The
  gentle round bumps stay, so floors still roll; they just don't have stairs in them. The wear is the highest of all
  the pieces at a spot, so there is no seam where a tunnel meets a cavern.
- **Result (seed 42):** tunnel floor spots with a ledge 20% → 3.4%, cavern floors 8.6% → 2.2%. Walking along the
  middle of tunnels: 4.1% of steps needed a jump → 1.25%.
- New checks: `tests/test_worn_floors.gd` (tunnel floors under 2% ledge steps; walls 2.6 m up still fully rough).

**Mistakes and hurdles (and fixes):**
- My first probe sorted spots badly: it called everything outside a cavern a "tunnel", so the steep feet of cavern
  walls counted as tunnel ledges, and the fix looked like it barely helped tunnels (43% → 38%). Looking at the 4 worst
  spots showed they were cavern edges, not tunnels. Fix: sort by which piece's floor you stand on, and count only
  real ledges (a step between two flat bits), not steep slopes.
- Each probe run took 6-11 minutes (the cave walk alone is 1.5-5 minutes, longer when other chats use the PC).
- My probe files (`test_zz_...`) would have run inside the full test list too. I stopped that run, moved them out,
  and closed the two Godots the stopped run left behind.
- Another chat (Kingdom Door, F1129) had an unsaved layout 23 in the same file, so this became layout 24, and I told
  the other chats. My to-do claim was committed without their unsaved lines.
- First version of the new check read the tunnel kind from the wrong place (`segments[i].k`, only set on dug
  mineshafts) and built two whole caves (6 minutes). Fix: the kind list `_seg_k`, one cave shared by both checks,
  and the old number written down (2 minutes).

**Left:** the owner's play test on a new world. Cavern edges (where the floor curves up into the wall) still have
ledges as before, on purpose: smoothing them would round off the walls' feet.
