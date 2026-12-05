extends TestCase
## F758: the connection bars over a friend's name.


func test_bars_follow_the_round_trip() -> void:
	check_eq(NetPing.grade(40.0, 1.0), 3, "a quick answer: 3 green bars")
	check_eq(NetPing.grade(250.0, 1.0), 2, "slow: 2 yellow bars")
	check_eq(NetPing.grade(900.0, 1.0), 1, "very slow: 1 red bar")
	check_eq(NetPing.grade(40.0, 6.0), 0, "no answer for over 5 s: lost")
	check_eq(NetPing.look(0)[0], "✕", "lost shows a cross")


func test_every_friend_name_tag_has_bars() -> void:
	var src := FileAccess.get_file_as_string("res://src/main.gd")
	check(src.contains("sig.name = \"Signal\""), "each friend's dwarf gets a Signal label")
	check(src.contains("ping.players = players_root"), "the ping node knows the dwarves")
