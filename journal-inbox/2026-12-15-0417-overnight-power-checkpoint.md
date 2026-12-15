# Overnight work checkpoint

Dec 15, 04:17 Dubai time. The Mac reported 5% on battery and roughly ten minutes left. Saved this checkpoint while the full suite was still running, in case the Mac sleeps or powers off.

- F1177, F1361, F745, F1231, F1135 and F1368 have their own focused results in the journal. F1320 has the first Cinderhold performance trace. Its second run still needs the texture cache conversion, which is paused while Godot runs the suite.
- F1321 snapshot ae6da87a051a23ea251b6469dc3bc8506cdff372 had passed more than 300 checks. The Hammerfall brick failure was fixed at 2e65e544 and passed all three focused checks. The two shrine failures cover shrine totals and ledge steps. The two cave layout checks cover cliff count and ledge and ramp clearance. The old cave fingerprints passed. No terrain or tolerance change shipped for those four failures.
- The full test command is in `/tmp/dnf-overnight.DVAQIl/suite-queue.sh` and the live log is `/tmp/dnf-overnight.DVAQIl/f1321-full.log`. An extra progress copy is in `.dnf-codex-tools/f1321/overnight-full-progress.log`. The runner can select a file with `only=` and a check with `fn=`. It has no built-in resume option.
- Unrun route probes are `shrine_route_probe.gd` and `ledge_ramp_probe.gd` in the scratch project. The companion Mac handover records unshipped fixes and the separate tower timing issue. F1362 skeleton work is gated on finishing the selected eight tasks before 08:00.
