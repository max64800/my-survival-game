## Dec 8: every shield charge hits only up close (F1203, part 2)

The owner said yes to giving every boss charge the same fix as the Prop Warden's. The Shield Brother, the Vault Captain (Brassgate), the King's Captain and the Halfhelm now hit only when they really run into you (1.5 m, was 3 m). Beetles already measure their charge from their own body size, so they didn't change. The check now looks at every creature, so a new long charge can't sneak back in. The Brassgate and King's Captains tests still pass.

**Hurdle:** the first staging helper read files as plain text, which dropped the Windows line endings in two files. Git then saw every line as changed. We re-staged them byte by byte, which kept the endings.
