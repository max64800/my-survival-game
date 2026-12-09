## Dec 9: Forge Golem fixes (shoulders, feet, fists) and the animated 3D page (F1305)

**What we did**
- **Shoulders:** the flat front plate is gone. A thick riveted iron band now curves over the top of each shoulder from front to back, hugging the stone. One row of big domed rivets runs down its middle, and an iron lug with a ring sits on top. (`stone_kit.surface_strap` got a `mid_rivets` option for this.)
- **Legs and feet:** a new hip stone tucks each leg up into the body. The thigh, shin and foot were made bigger and pushed together so every stone touches. The toes sit joined under the shin, so the red glow no longer shows through a gap.
- **Fists:** the fist stones moved back 0.14 (under the forearm). The wrist band was lowered so it sits right on top of the fist.
- **Checks:** 2 shape-only render rounds against the concept, then the full build: 3.3 m tall, 27k triangles, shimmer count 0. The model is saved straight into the game at `assets/models/monsters/forge_golem_v0.glb`.
- **3D page** (`journey/3d/forge_golem/index.html`): move buttons that turn the golem's parts around their joints:
  - idle breathing
  - heavy walk with dust
  - right and left wide haymakers
  - fist slam with an orange shockwave ring on the floor, low enough to jump
  - fist stuck in the floor, with a "hit it now" window

  Every attack has a slow wind-up, and the eyes blaze before each one. There is also slow motion, a grey dwarf for size, and a caption line. Nothing plays on load. The page was republished to the same link and checked live in the browser.

**Mistakes and hurdles**
- **Shimmer (two surfaces in the same place).** The first full check found 24 spots: the band lay too close to the shoulder stone, the toes' sides touched exactly, and the shin face matched the toe face. Fixed by lifting the band a little more, giving the toes different widths and offsets, and moving the toes back. Result: 0.
- **Ring placement.** The ring first sat beside the band instead of on it, and too high, which made the golem 3.36 m. It is now placed on the band's top point, a bit lower (3.31 m).
- **Render problems:**
  - Side close-ups were too dark to judge, so I added a second light.
  - In the foot views the big fist hid the leg, so I hid the arms for those shots.
- **Tool hiccups:**
  - A file search hung and had to be stopped.
  - Starting the little local web server was refused once, because it was mixed in with other commands. It worked when run on its own.
- **Model file in the folder.** The model file the page reads (`golem.js`, 4.8 MB) is not ignored by git. I deleted it from the repo folder after publishing so nobody commits it by accident. `README.txt` says how to rebuild it.

**Next:** the owner checks the moves on the page. Only after their OK: fight code, sounds, and placing the golem in Ember Deep.
