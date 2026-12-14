# Personality details for Dwarves V3

Rebuilt offline Dwarves V3.html from tools/dwarf_v3/harness.js and viewer.js. Added asymmetric shoulder pieces and stride-responsive belt gear. Ginger carries a pouch and wears sheepskin, Topknot has dark layered metal and apron plates, Elder has leaf scales and bottles, Blond has a star and compass. All geometry generated here. No gameplay roles or stats. Preserved cape settings and animation clips.

First pass followed strap tangents and swung across chest. Changed to upper arm position with shoulder and spine axes. Adjusted shell clearance after sleeves showed through. Instanced fur and leaves. Ran check_motion.mjs and build/gear-check.mjs across 16 loops including finite gear transforms and raised collar checks. Offline Chrome kit-test.cjs passed playback and version switch, checked front idle, running lineup and sprint side. Visual sampling only, no exhaustive collision test. Preview only, no Godot run or commit.
