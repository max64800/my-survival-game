## 2026-12-04: pulling the night shift's work, and a mistake from the FPS chat

**What happened:** the F417 commit (7f17fbce) broke dungeons in the saved version. To commit only its own lines
from files other chats were also changing, the FPS chat built a patch with no surrounding lines (`git apply
--cached --unidiff-zero`). The patch's line numbers counted the other chats' unsaved lines too, so 4 pieces
landed in the wrong spots: `batch_cells()` inside `_build()`, one line inside the wrong loop, and two light lines
outside their functions. The files on the PC were right, so every test there passed, but the saved copy could
not load DungeonBuild or Peephole. The night shift chat caught it and fixed it (54860c48).

**Lesson:** when committing only some lines of a shared file, build the patch with normal context (`git diff`
with 3 lines) or use `git add -p`, and load the committed copy (`git show HEAD:file`) before pushing.

**Pull:** main couldn't be pulled because Dec 3 chats had left unfinished work in 7 files (Cinderhold star
traps F988, smoother caves F1120, start hall / kingdom door). The owner chose to park it: it is all on the branch
`wip-dec3-leftovers` on GitHub (nothing lost), and main is now up to date. A chat that picks the work back up
starts with `git switch wip-dec3-leftovers`.
