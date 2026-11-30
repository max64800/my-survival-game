# Steam page: 16 new screenshots uploaded (Steam page)

**What we did**
- Uploaded the owner's 16 picks (2560x1440, sharp, with plants) to the Steam store page draft, all marked Gameplay + suitable for all ages, and deleted the 5 old blurry ones (owner chose this). Nothing was published ("Post as Coming Soon" untouched).

**Mistakes and hurdles**
- Steam's upload box ignores files put straight into its hidden file input. Fix: put them into a helper file box, then "drop" them onto Steam's drop area by script; Steam then showed them with an Upload button.
- New uploads came in with no category, so Steam still counted only the old 5 as gameplay. Fix: set each to Gameplay and saved.
- I fired two delete clicks on top of each other while removing the old shots, and Steam deleted one new picture too (the spiral tower wide). Fix: found it by the file fingerprint (Steam names screenshots after the file's SHA-1) and uploaded it again. Lesson: delete one at a time and wait for each to finish.
- Moving rows by script to change the order did not save, and it left an empty ghost row. A normal save removed the ghost. Lesson: change the order only by real dragging (or let the owner drag).
