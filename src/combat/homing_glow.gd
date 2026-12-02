class_name HomingGlow
## F1132: the Homing Stone's glow on a player (everyone sees it). A cool blue light that swells over the wait,
## and little sparks drifting up around the dwarf. Only looks: the host decides when it starts and stops.

const NAME := "HomingGlow"
const COLOR := Color(0.55, 0.8, 1.0)


static func set_on(body: Node3D, on: bool, seconds: float) -> void:
	var old := body.get_node_or_null(NAME)
	if old:
		old.queue_free()
		body.remove_child(old)
	if not on:
		return
	var root := Node3D.new()
	root.name = NAME
	body.add_child(root)
	var light := OmniLight3D.new()
	light.light_color = COLOR
	light.omni_range = 4.0
	light.light_energy = 0.2
	light.position = Vector3(0, 1.0, 0)
	root.add_child(light)
	var sparks := CPUParticles3D.new()
	sparks.amount = 40
	sparks.lifetime = 1.4
	sparks.position = Vector3(0, 0.2, 0)
	sparks.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	sparks.emission_ring_axis = Vector3.UP
	sparks.emission_ring_radius = 0.55
	sparks.emission_ring_inner_radius = 0.4
	sparks.emission_ring_height = 0.1
	sparks.direction = Vector3.UP
	sparks.spread = 10.0
	sparks.gravity = Vector3.ZERO
	sparks.initial_velocity_min = 0.6
	sparks.initial_velocity_max = 1.2
	sparks.scale_amount_min = 0.5
	sparks.scale_amount_max = 1.0
	var mesh := SphereMesh.new()
	mesh.radius = 0.025
	mesh.height = 0.05
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = COLOR
	mat.emission_enabled = true
	mat.emission = COLOR
	mat.emission_energy_multiplier = 3.0
	mesh.material = mat
	sparks.mesh = mesh
	root.add_child(sparks)
	var t := root.create_tween()
	t.tween_property(light, "light_energy", 3.0, seconds)
	Sfx.play("crystal", body.global_position + Vector3.UP, -6.0, 1.3)
