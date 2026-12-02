extends TestCase
## F1097 (owner, Dec 2): the loading bar glides (never back, no jumps, always moving) and is full only when the
## world is really ready; the tips and pictures are all there.


func test_bar_glides_and_finishes_only_when_done() -> void:
	var v := 0.0
	var goals := [0.0, 0.15, 0.15, 0.9, 0.3, 1.0, 1.0]  # (real progress jumps, even goes back, and says 100%)
	for g in goals:
		for i in 300:
			var dt := 1.0 if i == 7 else 1.0 / 60.0  # (one long freeze among them)
			var n := LoadingScreen.glide(v, g, false, dt)
			check(n >= v, "never goes back (%.3f -> %.3f)" % [v, n])
			check(n - v <= 0.026, "no jump (%.3f -> %.3f)" % [v, n])
			check(n > v or v >= LoadingScreen.CAP - 0.0001, "never sits still (%.3f)" % v)
			v = n
	check(v < 1.0, "not full while the world isn't ready (%.3f)" % v)
	check(v > 0.9, "but close to it (%.3f)" % v)
	for i in 600:
		v = LoadingScreen.glide(v, 1.0, true, 1.0 / 60.0)
	check(v > 0.999, "full once it's done (%.3f)" % v)


func test_tips_and_pictures_exist() -> void:
	check(LoadingScreen.TIPS.size() >= 15, "about 15 tips")
	for t in LoadingScreen.TIPS:
		check(t.length() <= 80, "tip short enough for one line: " + t)
	check(LoadingScreen.PICS.size() >= 6, "6-10 pictures")
	for p in LoadingScreen.PICS:
		check(LoadingScreen._load_pic(LoadingScreen.PICS.find(p)) != null, "picture loads: " + p)
