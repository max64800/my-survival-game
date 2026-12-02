## Dec 2, 2026: the Kingdom Door art (F1129), finished and OK'd

**What we did.** Built the Kingdom Door's models in Blender by script (`tools/asset_forge/builds/kingdom_door.py`) and
showed them on a 3D page, round after round, until the owner said yes: the great gate wall with glowing runes, a round
stone door that rolls away, two king statues and broken pillars.

**Hurdles and how they were fixed.**
- *The king statues took the most rounds.* Hand-built body + carved face: "the head looks slapped on". Cutting the whole
  statue out of pictures (picture-to-3D): "Play-Doh". Front and back pictures bent round him: better, but "two sides" and
  a hammer that looked painted on. What worked: ChatGPT drew the king from the front, side and back; every slice of him
  is an oval, and each spot is carved by the pictures that face it, blending smoothly round him (`king_carved`). The
  hammer is built for real, straight, going up into his fists.
- *Claude's mistake:* the first blend was too wide, so both pictures' arms showed at the corners (ghosts). Narrowed it.
- *The back's colours differed* (ChatGPT painted each picture a little differently): the cutter now gives the side and
  back pictures the front's average colour and contrast.
- *The door looked like a pancake* (0.36 m thick for a 7.3 m wheel): now 1.1 m, with copper bands round the edge.
- *The roll-away slot showed from the side*: it now stops 15 cm short of the wall's end.
- *One statue looked twisted*: both turned toward the middle; now both face straight ahead.
- The shell broke on a very long command; writing the code to a file first fixed it.

**Next:** putting it all in the game (bigger spawn hall, the door opening when touched, starting the quest), in a new chat.
