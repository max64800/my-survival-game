# Iron King moves 3D page (F981)

1. Record the moves in the game (best with a fixed frame rate):
   `--audio-driver Dummy --fixed-fps 30 --path . -- claude=ironking_anim ironking ironanim=<dir> seed=42`
   This writes `iron_king_moves.gltf` / `.bin` / `.json` and `textures/` (about 2 minutes).
2. `python prep_page.py <dir> <web>` writes `king.json`, `king_0..3.txt`, `moves.json` and `tex/*.jpg` into `<web>`.
3. Put the page's `index.html` in `<web>` (read the live page first), then publish it with those files.
   The page replays the ghost dissolve from `moves.json` (`dissolve` + `fades`) with the same math as `IronKingFade.dot_at`.
