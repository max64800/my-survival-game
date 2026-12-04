class_name FreeCam
extends Node3D
## F1137 (owner, Dec 4): a free camera for screenshots, dev builds only (F4).
## The dwarf stays where he is; only the camera flies (through rock, any way), the HUD hides.
## Mouse looks, WASD moves, Space up, Ctrl down, Shift fast. F4 again snaps back to the dwarf's own camera.
## Same idea as the robots' camera in dungeon_test_start.gd `_free_cam`, but steered by hand.

const SPEED := 8.0
const FAST := 35.0

var cam: Camera3D
var _dwarf: Dwarf
var _hud: Node  ## the HUD (a CanvasLayer in the game; anything with `visible`)
var _hud_was_visible := true
var _yaw := 0.0
var _pitch := 0.0
var _vel := Vector3.ZERO


func _init(dwarf: Dwarf, hud: Node) -> void:
	name = "FreeCam"
	_dwarf = dwarf
	_hud = hud


func _ready() -> void:
	cam = Camera3D.new()
	cam.near = 0.05
	cam.far = 400.0
	add_child(cam)
	var from: Camera3D = _dwarf.camera if _dwarf and _dwarf.camera else get_viewport().get_camera_3d()
	if from:
		cam.fov = from.fov
		global_position = from.global_position
		var fwd := -from.global_basis.z
		_yaw = atan2(-fwd.x, -fwd.z)
		_pitch = asin(clampf(fwd.y, -1.0, 1.0))
	_apply_look()
	cam.current = true
	if _dwarf:
		_dwarf.input_enabled = false  # the dwarf stands still and ignores keys and mouse
	if _hud:
		_hud_was_visible = bool(_hud.get("visible"))
		_hud.set("visible", false)


## Back to the dwarf: his camera, his keys, the HUD. Then this node goes away.
func leave() -> void:
	if _dwarf:
		_dwarf.input_enabled = true
		if _dwarf.camera:
			_dwarf.camera.current = true
	if _hud:
		_hud.set("visible", _hud_was_visible)
	queue_free()


func _apply_look() -> void:
	rotation = Vector3.ZERO
	cam.basis = Basis(Vector3.UP, _yaw) * Basis(Vector3.RIGHT, _pitch)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		leave()  # Esc: back to the dwarf first (the pause menu lives in the hidden HUD)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and Controls.captured():
		var sens := Controls.MOUSE_SENSITIVITY * Controls.mouse_scale
		_yaw -= event.relative.x * sens
		_pitch = clampf(_pitch - event.relative.y * sens, -1.5, 1.5)
		_apply_look()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton:
		get_viewport().set_input_as_handled()  # no digging, building or swinging while the camera is away


func _process(delta: float) -> void:
	step(delta, Input.get_vector("move_left", "move_right", "move_forward", "move_back") if Controls.captured() else Vector2.ZERO,
		(float(Input.is_action_pressed("jump")) - float(Input.is_action_pressed("dodge"))) if Controls.captured() else 0.0,
		Input.is_action_pressed("run"))


## One fly step: `move` = WASD (x right, y back), `up` = Space/Ctrl (-1..1), `fast` = Shift.
func step(delta: float, move: Vector2, up: float, fast: bool) -> void:
	var dir := cam.basis * Vector3(move.x, 0, move.y) + Vector3.UP * up
	var speed := FAST if fast else SPEED
	_vel = _vel.lerp(dir.normalized() * speed if dir.length() > 0.1 else Vector3.ZERO, minf(1.0, delta * 8.0))
	global_position += _vel * delta
