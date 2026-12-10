# Chain Warden page: the full fight, punch → 1-2 → hook, with no rests (F1315)

**What we did**
- The owner felt a long wait after the punch before he attacked. In the fight move, the punch now ends with his fist half back, and that pose flows straight into the swing wind-up. The first swing hits 1.2 s sooner than before.
- After the 1-2 he goes straight on (no return to standing) into the hook throw. He hooks the dwarf where it is, about 3 m away, and drags it in to his feet.
- The button is now called "Punch, 1-2, hook (full fight)".

**Mistakes and hurdles**
- The hook-drag code always pulled the dwarf from one fixed spot (4.2 m out), so it would have snapped the dwarf there first. Now it pulls from wherever the dwarf actually stands.
- The "no verdict" from the auto-mode check happened again when a file edit and a browser check went in one step. Sending them one at a time fixed it.
