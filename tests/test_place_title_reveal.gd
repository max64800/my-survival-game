extends TestCase
## The place name that comes up when you find a place (owner, Dec 2): read out letter by letter, each letter
## flickering through runes first (Compass.reveal_bbcode), in IM FELL English with the rune font behind it.


func test_letters_come_one_by_one_through_runes() -> void:
	var col := Color(1, 0.6, 0.2)
	var at_start := Compass.reveal_bbcode("Crown Keep", col, 0.0)
	check(not "ᚠ" in at_start and at_start.count("#00000000") == 9 * 2, "nothing shows yet, every letter is see-through")
	var first_flick := Compass.reveal_bbcode("Crown Keep", col, Compass.REVEAL_DELAY + 0.01)
	var rune_hex := Compass.RUNE_COLOR.to_html(false)
	check(rune_hex in first_flick and first_flick.count("#00000000") == 8 * 2, "the first letter is a rune, the rest still hidden")
	var done := Compass.reveal_bbcode("Crown Keep", col, Compass.reveal_time("Crown Keep") + 0.01)
	check(not rune_hex in done and not "#00000000" in done, "after reveal_time every letter has landed")
	check_eq(done.count(col.to_html(false)), 10, "each landed letter (and the space) has the place's colour")
	check("Crown" in done.replace("[/color][color=#%s]" % col.to_html(false), ""), "and the real letters are shown")


func test_every_place_name_reads_out_in_good_time() -> void:
	var longest := ""
	for n: String in Landmarks.RUIN_NAMES.values():
		longest = n if n.length() > longest.length() else longest
	for d: Dictionary in DungeonList.LIST:
		longest = d.name if String(d.name).length() > longest.length() else longest
	check(Compass.reveal_time(longest) < 7.0, "the longest name (%s) is read out in under 7 s" % longest)
	check("[lb]" in Compass.reveal_bbcode("[", Color.WHITE, 10.0), "a [ in a name can't break the text")


func test_the_title_font_has_runes() -> void:
	var f := Compass._title_font()
	check(f.base_font != null, "IM FELL English loads")
	check(f.fallbacks.size() == 1 and (f.fallbacks[0] as Font).has_char("ᚠ".unicode_at(0)), "the rune font is behind it")
