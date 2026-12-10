# Soot Moth rebuild at Chain Warden detail (F1317), Dec 10

## What the owner asked
Give the Soot Moth the same level of detail and "wow" as the Chain Warden: nothing static or bland.

## What we did
- **Reference picture:** one new ChatGPT concept, a detailed soot moth with burnt, glowing wing edges, eye-spots,
  a thick fur ruff and feathery antennae (`assets/concepts/creatures/new_enemies/soot_moth_v3_detail.png`).
- **New model script** `tools/asset_forge/builds/monster_soot_moth_v1.py` (the old v0 script stays as it was). It builds:
  - **Wings** with ragged, torn outlines, burn holes with glowing rims, branching veins, rows of tiny scales,
    zig-zag bands, an eye-spot on each wing and a charred edge that glows orange like an ember.
  - **Fur:** hundreds of flat, layered locks (a 3-row ruff, rows of chest fur, a fringe on every belly band, face fluff).
    The seams between the belly bands smoulder.
  - **Feathery antennae,** segmented legs with spikes and hooked grab claws, a fanged mouth and glowing eyes.
  - Small glowing ember blobs on the body.
- **Palette hook:** `stone_kit.py` palettes can now bring their own dark-to-light map (`hfun`). The moth's wings use it
  to fade from charcoal at the body to rust at the tips. Other models aren't affected.
- **3D page** `journey/3d/soot_moth/` with rest, hover, fly-in-a-circle, swoop ("Snatch!") and grab moves, a dwarf to
  dive at, wing flapping, ember dust shaken off the wing edges, and test helpers like the Chain Warden page has.
- It keeps every part name the game uses (wing, web_mid, web_tip, antenna, antenna_tip, grab, talon, body),
  so the game can swap it in later. Game integration waits for the owner's OK.

## Mistakes and hurdles
- **Uploading the picture to ChatGPT failed.** A text-only prompt still gave a good picture, so we used that.
- **Build 1 crashed** while joining the left wing ("StructRNA of type Object has been removed"). The script picked
  the left wing after Blender had already deleted it during the right-side join. Fixed by listing both sides' parts first.
- **Build 1 had 337 shimmer clashes** (two surfaces in the same place, rule 2): every fur lock was its own piece
  lying on the body. Fixed by making the body and all its fur ONE piece, so the carving melts them into one surface.
  Locks near the wing roots are left out.
- **Build 2 had 2 clashes** between the body and the head. Fixed by merging the head into the same piece.
- **Round-1 review (my own render check):** the fur looked melted, the glowing edge was dashed, the eye-spots looked
  like targets, the antennae were black, and there were too many ember dots. Round 2 made the fur locks longer and
  lifted, the edge glow continuous, the eye-spots softer, the antennae lighter at the tips, and the dots fewer.
- **Build 3 had 8 clashes:** the longer chest and belly locks now reached into the leg hips. Fixed with a check that
  leaves out any lock reaching into the hip area.
- **On the page, the swoop flew out of the picture and into the dwarf.** Fixed by moving the dwarf and the point
  where the moth strikes.
