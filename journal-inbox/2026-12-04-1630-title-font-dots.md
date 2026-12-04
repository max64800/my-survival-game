## Dec 4: the little dots in the title font (F1136)

**What we did:** the loading screen's "Making your world…" had tiny specks around K, U and R. The to-do guessed the
black outline. A test picture with the outline off still had the specks, so that guess was wrong. Side-by-side pictures
showed every "sharp mode" (MSDF, on since Nov 24 for the scaled bag, F832) version had specks, and the normal mode was
clean. Cause: Cinzel is a "variable" font (one file with a weight slider), and its letters are built from overlapping
pieces. MSDF draws little specks where pieces overlap.

Fix (owner chose it): a new font file, `assets/fonts/Cinzel-Bold.ttf`, with Bold fixed in and the overlapping pieces
joined into one outline per letter. It's made by `tools/fonts/make_cinzel_bold.py` (free tools fonttools + skia-pathops),
still drawn in sharp mode, and used by every title and button (`UiKit.heading_font`). Check added in `test_ui_kit`.
Logged in CREDITS.md (the font licence allows changed copies; Cinzel has no reserved name).

**Mistakes and hurdles:**
- The to-do's guess (outline) was wrong; a quick picture with and without it settled it before changing anything.
- Installing the font tools was first blocked by the safety check; the owner OK'd it through a multiple-choice question.
  Then `pip` installed into a different Python than `python3`; `python3 -m pip` fixed that.
- fontTools renamed the "remove overlaps" option (now `overlap=OverlapMode.REMOVE`); the first run crashed on the old name.
- A new font gets imported in normal mode; its `.import` file needed `multichannel_signed_distance_field=true` to match
  the other fonts.
