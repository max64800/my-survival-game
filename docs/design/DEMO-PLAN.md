# Steam demo readiness (F311)

Owner’s Dec 7 scope is the normal Zone 1 start, three dungeons, and co-op for up to four.
The demo ends at Pell’s Dig or after 90 minutes per world. The owner’s event target is 5,000
wishlists. The last recorded count was under 1,000 on Dec 7.

## Next Fest dates

Steamworks confirmed that February 22–March 1, 2027 was canceled. The January signup and
review dates in the old plan are obsolete. June is the next listed edition. Steam plans
October 2027 after that. [February cancellation](https://partner.steamgames.com/doc/marketing/upcoming_events/nextfest/feb_2027)
· [June schedule and eligibility](https://partner.steamgames.com/doc/marketing/upcoming_events/nextfest/june_2027)

| Milestone | Steamworks date for 2027 |
|---|---|
| Base-game registration closes | Apr 25 at 11:59 p.m. PDT (Apr 26 at 10:59 a.m. Dubai) |
| Submit demo build and store materials for Press Preview | May 10 |
| Submit all required items for the festival | May 24 |
| Press Preview opens | Jun 3 at 10 a.m. PDT (9 p.m. Dubai) |
| Next Fest | Jun 14–21, beginning and ending at 10 a.m. PDT (9 p.m. Dubai). Demo must be live by the start. |

May 10 and May 24 are submission dates. Leave time for review and a second submission if
needed. Steam requires store review even when the demo uses the base game’s page. The
base game must have a public store page, remain unreleased through the event, and can
participate in only one edition. A demo can be released early under the published rules.
Check the base game’s eligibility and registration badge in Steamworks when the owner
makes the event decision. [Next Fest rules](https://partner.steamgames.com/doc/marketing/upcoming_events/nextfest)
· [Demo release checklist](https://partner.steamgames.com/doc/store/application/demos)

## What’s built

| Area | Current behavior |
|---|---|
| Start | The same Zone 1 opening as the full game, with the starting cave, crafting, building, ruins and rune shrines. The Kingdom Door can start the quest, whose later steps require full-game dungeons. |
| Dungeons | Moss Gate, Lamp Tunnel and Pell’s Dig are open. Later dungeons are marked “In the full game” and have entrance seals. |
| Ending | Beating Pell’s boss brings up the wishlist screen and lets players keep exploring. Running out of time shows the wishlist screen and sends players back to the menu when they choose to leave. The link opens the full game’s Steam page. |
| Clock | The host uses the world’s saved play time. The 90 minutes start once loading finishes. The host sends warnings near 10 and 1 minute left. A timed-out world shows the ending again on reload. |
| Co-op | The demo uses its own Steam App ID. Up to three friends can join the host’s world. The host decides the ending and sends it to the group. The Steam join and reconnect changes from F347 and F348 are built and await a real Steam playtest. |
| Saves | Demo worlds use `user://demo_saves`, with no transfer to the full game. Graphics and control settings share the usual profile. Test and robot runs use separate save folders. |
| Windows build | The `Windows Demo` preset enables the demo feature. The demo App ID was recorded as linked to the base game on Dec 7. The preset excludes concept art. The actual package size and the current depot, build and review status still need confirmation. |

## What to do first

- [ ] Run one fresh demo world from the opening through Pell’s Dig. Check that all three
  dungeons appear (F1177), that the early directions and recipes make sense (F103 and
  F108), and that loading and combat feel steady (F309, F1146 and F417). Confirm the
  seals hold and note any crashes with the seed and location.
- [ ] Check both endings with isolated saves. Reload just below and above the time
  limit. Check the cursor, wishlist link, “Keep exploring” and “Back to the menu.”
  Use Godot 4.7.2 and hand over the shared process slot before starting.
- [ ] Test a clean Windows release export on a second PC without Godot. Keep the
  executable, data pack and required extension binaries together. Confirm the demo
  package size and make sure both Voxel Tools and GodotSteam load.
- [ ] Run the exported demo over Steam with two PCs and two accounts. Test invites,
  joining a heavily dug world, reconnecting to the same dwarf and bag, and both
  endings on host and client. Verify capacity for four before advertising it.
- [ ] Before submission, prepare the demo depot and build, review the store materials
  against the shipped content, and confirm the base game’s promises against its
  launch scope (regions, ruins, gear tiers, runes, dodge and parry, bosses, raids,
  darkness, rune memories, and four-player online co-op). The depot, upload, Steam
  review, registration and release steps
  require owner authorization.

## Owner decisions

- June or a later edition, based on the current wishlist count and the demo’s readiness.
  Use June as the planning target and keep the 5,000-wishlist goal.
- Whether to release the demo early for wishlists, aim for Press Preview, or debut at
  the event.
- Whether to use the base game’s page for the demo or prepare a separate demo page.
  Measure the first export before deciding whether a smaller download needs art changes.
