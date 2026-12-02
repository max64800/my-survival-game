class_name Lava
## Molten metal (F1060, F1065, owner Dec 2): the moving lava look (src/art/lava.gdshader) and the sparks that drift up
## off it. Used for the lava tiles (dungeon/molten_pool.glb: Emberdeep's Crucible Pit and Quench Hall, Hammerfall's
## molten channel) and the Forge Foreman's Molten Pour.

const MODELS := ["dungeon/molten_pool.glb"]  ## models drawn with the lava look instead of their own paint

static var _shared: ShaderMaterial


## The lava look, shared by every lava tile (one material: they all flow together).
static func material() -> ShaderMaterial:
	if _shared == null:
		_shared = fresh()
	return _shared


## Its own copy (the pour fades its heat and moves its front without touching the pit).
static func fresh() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://src/art/lava.gdshader")
	return m


## Sparks and little glowing flecks drifting up off the metal over a `size` (x, z metres) patch round `pos` (local
## to `parent`), `amount` alive at once.
static func sparks(parent: Node3D, pos: Vector3, size: Vector2, amount := 10, rise := 2.5) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = amount
	p.lifetime = 2.6
	p.randomness = 0.6
	p.preprocess = 2.0
	p.visibility_aabb = AABB(Vector3(-size.x, -0.5, -size.y), Vector3(size.x * 2.0, rise + 3.0, size.y * 2.0))
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(size.x * 0.5, 0.05, size.y * 0.5)
	pm.direction = Vector3.UP
	pm.spread = 25.0
	pm.initial_velocity_min = rise * 0.25
	pm.initial_velocity_max = rise * 0.6
	pm.gravity = Vector3(0, 0.15, 0)
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.6
	pm.turbulence_noise_scale = 1.5
	pm.scale_min = 0.5
	pm.scale_max = 1.2
	var fade := Gradient.new()
	fade.set_color(0, Color(1.0, 0.85, 0.4, 1.0))
	fade.set_color(1, Color(0.9, 0.2, 0.02, 0.0))
	var ramp := GradientTexture1D.new()
	ramp.gradient = fade
	pm.color_ramp = ramp
	p.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.05, 0.05)
	var qm := StandardMaterial3D.new()
	qm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	qm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	qm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	qm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	qm.vertex_color_use_as_albedo = true
	qm.albedo_texture = Fire._soft_tex()
	q.material = qm
	p.draw_pass_1 = q
	p.position = pos
	parent.add_child(p)
	return p
