## 2026-12-10 — Chain Warden: chain links now hook through each other (F1315 round 5c)

**What we did**
- The owner's picture showed hanging chain links floating apart with gaps. The owner OK'd fixing it.
- Cause: link spacing was guessed from the link's thinnest size (0.022 m), as if the metal ring were that thin
  in every direction. The real ring is chunkier (0.027 m wall), so links sat 11.3 cm apart while the hole inside
  each link is only 10 cm long. Each link stopped just short of the next one.
- Fix (journey/3d/chain_warden/index.html, link setup in onModels): spacing is now measured straight from the
  link model: the length of the hole inside it (2 x 0.05 m, x 0.97). New spacing 9.7 cm. Front view checked:
  links hook through each other. Published version 1796906630-0d12.

**Mistakes and hurdles**
- The old spacing rule looked right on paper but used the wrong measurement. Measuring the hole on the actual
  model was simpler and is right for any link model.
