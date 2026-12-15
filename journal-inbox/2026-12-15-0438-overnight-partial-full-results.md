# Overnight full run stopped on battery

The isolated Godot 4.7.2 full run at ae6da87a051a23ea251b6469dc3bc8506cdff372 ran for about 54 min and reached 308 passes and five failures. The Mac reached 2% and the system reported its final battery warning at 04:37 Dubai time. Stopped the test and the paused importer. No test processes remained. No game saves were used.

- The Hammerfall mossy wall fixture failure was fixed separately at 2e65e544 and all three brick checks passed on replay.
- All three shrine types appeared on seeds 42 and 7, with totals 10 and 9 against 12 expected. Two ledge approaches exceeded the step check. Seed 42 had two cliff exits against three expected, four of 78 tight ledge samples, and two of 84 tight ramp samples. The four affected checks are still open. The historic cave fingerprints passed.
- Cold seed 2 took 547.8 s to choose ruin sites and 518.5 s to repair walking routes. The two-seed check later passed. A scratch-only profiler in `/tmp/dnf-overnight.DVAQIl/f1320-seed2-profile` times each ruin search individually. The script passed Godot's parse check. The ledge/ramp and shrine route probes also passed parsing. None of the three probes has run to completion.
- The partial log is in `.dnf-codex-tools/f1321/overnight-full-progress.log`. The full runner wrote no final summary because it was interrupted. The bulk texture conversion stopped at 29%. The card-compression settings check passed, but the follow-up Cinderhold measurement is pending. F1362 was gated on the eight picks and was not started.
