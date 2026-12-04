extends TestCase
## F785: a big blow widens the view a little for a blink, then it eases back. Small, and off with Camera shake at 0.


func test_kick_shape() -> void:
	var amt := DwarfFeel.FOV_KICK_BIG
	check(amt >= 3.0 and amt <= 5.0, "the biggest kick stays small (%.1f degrees)" % amt)
	check_eq(DwarfFeel.fov_kick_at(0.0, amt, 1.0), 0.0, "no kick once it has run out")
	var t := DwarfFeel.FOV_KICK_TIME
	var peak := 0.0
	var peak_at := 0.0
	for i in 31:
		var left := t * (1.0 - i / 30.0)
		var k := DwarfFeel.fov_kick_at(left, amt, 1.0)
		check(k <= amt + 0.001, "never wider than the kick")
		if k > peak:
			peak = k
			peak_at = i / 30.0
	check(peak > amt * 0.95, "it reaches the full kick (%.2f)" % peak)
	check(peak_at < 0.4, "quick out, slower back (peaks at %.0f%% of the time)" % (peak_at * 100.0))
	check(DwarfFeel.fov_kick_at(t * 0.02, amt, 1.0) < amt * 0.3, "almost back to normal at the end")
	check_near(DwarfFeel.fov_kick_at(t * 0.7, amt, 0.5), DwarfFeel.fov_kick_at(t * 0.7, amt, 1.0) * 0.5, 0.001,
		"half camera shake = half the kick")
	check_eq(DwarfFeel.fov_kick_at(t * 0.7, amt, 0.0), 0.0, "Camera shake at 0: no kick at all")


func _ready_dwarf() -> Array:
	var root := Node3D.new()
	tree.root.add_child(root)
	var auth := GameAuthority.new()
	auth.drops_root = root
	root.add_child(auth)
	var dwarf := Dwarf.new()
	root.add_child(dwarf)
	dwarf.global_position = Vector3(0, 0.05, 0)
	auth.add_player(1, dwarf)
	return [root, dwarf]


func _settle(n := 40) -> void:
	for i in n:
		await tree.physics_frame


func test_kick_on_the_real_camera() -> void:
	Controls.setup()
	var shake_was := SoundSettings.camera_shake
	SoundSettings.camera_shake = 1.0
	var made := _ready_dwarf()
	var dwarf: Dwarf = made[1]
	await _settle()
	var base := dwarf.camera.fov
	dwarf.fov_kick(DwarfFeel.FOV_KICK_BIG)
	var widest := base
	for i in 10:
		await tree.physics_frame
		widest = maxf(widest, dwarf.camera.fov)
	check(widest > base + 2.0, "the view widens on a big blow (%.1f -> %.1f)" % [base, widest])
	check(widest < base + DwarfFeel.FOV_KICK_BIG + 0.5, "but only a little")
	await _settle()
	check_near(dwarf.camera.fov, base, 0.3, "and eases back to normal")
	dwarf.fov_kick(DwarfFeel.FOV_KICK_BIG)
	await _settle(3)
	dwarf.fov_kick(1.0)
	check(dwarf._fov_kick_amt >= DwarfFeel.FOV_KICK_BIG, "a small kick doesn't cut a bigger one short")
	await _settle()
	SoundSettings.camera_shake = 0.0
	dwarf.fov_kick(DwarfFeel.FOV_KICK_BIG)
	widest = base
	for i in 12:
		await tree.physics_frame
		widest = maxf(widest, dwarf.camera.fov)
	check_near(widest, base, 0.05, "Camera shake at 0: the view never moves")
	SoundSettings.camera_shake = shake_was
	made[0].free()
