## Dec 11: F1343, new picks and beards for the skeleton miners

**What we did.** The skeleton miners' pickaxes and beards were still blocky (F1343, back from F616). They are now
hand-built in Blender by script, the same way as the Chain Warden and the F941 weapons, in a new file
`tools/asset_forge/builds/skeleton_gear.py` that `kaykit_miners.py` calls.
- The pick: one curved iron head through a real eye, a slightly bent oak handle with a knob at the end, a leather
  strap wound round the grip, two iron bands, dark rusty iron with brighter worn tips. The Lost Miner's has a chisel
  end with nicks; the Foreman's big pick has two points and riveted side straps.
- The beard: a solid mass under the jaw, two rows of thick wavy locks that gather into three clumps, and a heavy
  drooping moustache.
- A 3D review page (old and new side by side, zoom on beard or pick, stand/swing/walk):
  `tools/art/f1343_miner_gear_page/`. The owner OK'd both and asked for the **whole skeleton** to be rebuilt next (F1362).
- In the game on all 7 miners (3 Lost Miners, Foreman, 3 Tunnel Rats). Model checks clean (apart from the Rat's old
  FLOAT), test_skeleton_miners passes.

**Mistakes and hurdles.**
- The browser link (chrome-devtools) timed out at the start, so no new ChatGPT sheet was made. The pick iron uses the
  picture from an earlier ChatGPT armour sheet, the beard's strand texture is made by script. Later the browser worked.
- "Material has been removed" crash: I kept materials in a list, but the build empties the scene between creatures.
  Fixed by looking materials up by name each time.
- Round 1 beard looked like icicles (straight, even, needle tips, tiny moustache). Round 2: clumped wavy locks in
  two rows and a moustache sized to the beard.
- The Tunnel Rat is hunched, so his lock tips went back into his poncho. Fixed by making locks lean forward all the
  way down.
- Model check found three new shimmers (two surfaces in one place):
  the leather strap lay flush on the squarish handle (now follows the handle's real outline, 1 mm above it);
  two beard locks met tip to tip in the middle clump (clumps now stay a little spread);
  and the Lost Miner's helmet touched his skull. That last one was sneaky: the old beard rolled the build's shared
  dice, and the new one didn't, so the helmet's dents came out different. Fix: the old beard blocks are still made
  (so the dice roll the same) and then thrown away.
- The build leaves a scratch `_tex` folder in `assets/models/creatures` (it always did); deleted after each build.
