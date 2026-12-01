## Dec 1: Committing every chat's leftover work (owner: "coordinate with the other chats to commit and push everything")

**What we did**
- The Brassgate chat pushed its own work, plus 6 finished local commits from other chats that were waiting.
- The only other open chat (cave walk) pushed its own work. The other ~280 changed files belonged to chats that were
  already closed. The owner chose "check, then commit by topic". The files had no personal paths, names, emails or keys,
  the game started with no script errors, and the leftover tests passed. They went in as 8 topic commits: Brickcrown +
  Pillar Spiral, Hald's tomb (F910), F8 tabs + food slots, Hearthbrick kit, bronze armour + King's Guard, Prow Hall page,
  pictures/.uid/.import files, and the lists.

**Mistakes and hurdles**
- **`tests/test_ruin_brickcrown.gd` never finishes** (stopped after 10 minutes). It is very likely why several full test runs
  hung for 2 hours or more today. It was left uncommitted so it can't hang everyone's runs. Next Brickcrown chat: find the loop.
- Left out on purpose: the craft_2.ogg deletion (it breaks test_armoury_bench; restoring it needs the owner's OK),
  monster.gd, monsters.gd and monster_manager.gd (only line-ending changes), and .uid files of deleted debug tests.
- Claude first thought the 2:36 PM full run was its own; it belonged to the cave walk chat. Claude's own stop request
  for it was (rightly) refused.
- Three full test runs from closed chats (started 2:46, 3:03, 3:04 PM) are still running; Claude may not close them.
