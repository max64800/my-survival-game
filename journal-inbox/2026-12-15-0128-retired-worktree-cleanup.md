# Dec 15 · Retired worktree cleanup

Removed the three idle Dec 10 Claude worktrees after confirming main contained their commits, their tracked files were clean and no process had a file open there. Kept their branches. Archived unique local files and editor state beside the project and verified the archive against SHA-256 hashes before removal. Excluded regenerable Godot imports. Finder recreated .DS_Store in two otherwise empty folders; removed those after inspecting them.

Measured 10.8 GB free before removal and 29.6 GB after. The main project now measures 13.7 GB. Main, F311 and F736 remain registered. No game test was needed for this storage cleanup.
