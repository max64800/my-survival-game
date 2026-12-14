# 2026-12-14 Dwarves V2 review

- Reviewed the four current player GLBs, the approved F737 face concepts, the existing dwarf animation viewer, and the F1362 skeleton turntable. Kept the four identities and made the Topknot broader, the Elder narrower, Ginger stout, and Blond a little taller. Added work boots, shaped sleeve layers, hand-modeled hardware, stitched leather, an Elder hood, and Blond's back harness.
- Built all four from scratch in Blender with painted mesh colors, tapered hair locks, three woven strands in each braid, and articulated limbs. The web preview poses the limbs and applies delayed, limited flex to each groom and the pouch. The movements are authored loops for model review.
- Fixed reversed winding on swept hair and edge details, intersections at the bracers and braid clasps, a bare patch in Ginger's back hair, and lineup camera clipping. The first offline bundle resolved the CommonJS edition of Three.js, which needed Node globals. Pointed the bundle at the browser ES module and verified it from a local file.
- Verified all four exports in Blender, checked mesh positions, color attributes, joints, and flex group metadata. Isolated Chrome passed offline loading with network requests blocked, the four-dwarf lineup, camera presets and orbit, hop scrubbing and frame stepping, walk playback, reduced motion, and the narrow mobile layout. Inspected front and back lineups and side views during motion. Preview only, so the Godot game suite and in-game rig checks were outside this pass.

To rebuild the standalone page from the repository root, use Blender 5.3 and the existing Node modules in video/editor/motion.

    python tools/quiet_run.py <blender-executable> -b -t 4 --python-exit-code 1 --python tools/dwarf_v2/build_models.py -- tools/dwarf_v2/build
    node tools/dwarf_v2/build.cjs
