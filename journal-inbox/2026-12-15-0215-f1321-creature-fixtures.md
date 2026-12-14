# F1321 · Beetle charge and cave pack tests

The quick suite's beetle checks ran on uneven generated rock. The same attacks now run against a dwarf on a level physical lane. The tests still check launch direction, charge reach, damage, knockdown and the full recovery window. All three beetle charge checks passed, including the unchanged parry rule.

The pack test now waits for the first room's spawn area to be loaded. It follows that room's own creatures, checks that no second pack is scheduled and counts each drawn frame until every creature appears. It passed on Godot 4.7.2. The first attempt was stopped when another Godot import started. The retry waited for the shared slot and used the same isolated test data.

Both game-name checks passed after the isolated profile preserved the original save folder suffix. The canonical project setting was checked separately. No game or save path code was changed for these tests.
