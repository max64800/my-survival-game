## Dec 13: Brass Vault play test logged (F1377-F1387)

**What we did:** The owner played the Brass Vault (Brassgate Vault) with the new sword and gave a big feedback round.
Claude logged 11 new items (F1377-F1387) in FEEDBACK.md and raised F1362 (rebuild the whole skeleton miner) to said 2× and priority.
The items are: the sword poking into the head while running, skeletons that stop fighting, ghosts inside each other,
the hotbar showing bandages while right click asks for the crossbow, silent crushers, more crushers by doorways and in the
crusher room, enemies placed in corners (not by the door), a stronger Vault Captain (+30% health and damage),
getting up where you were hit instead of where the ragdoll landed, green poison on floor spikes, and the Vault Captain's shield
(in front when he dashes and attacks, odd bit in the middle, blocks that seem random).

**Hurdles:** Three other chats were already busy on the Quiet Graves round (dwarf glow, ghosts + sounds, camera + aim).
Claude checked them first (git log, FEEDBACK claims, ListAgents) and split the new work into four new chats so no two
chats change the same code: the ghost overlap waits for the ghost chat, and the player fixes (sword grip, hotbar, ragdoll)
wait for the camera + aim chat, because both change the player's code.
"Mini boss" in the owner's words is the Vault Captain (the plan calls him the dungeon's final boss).
