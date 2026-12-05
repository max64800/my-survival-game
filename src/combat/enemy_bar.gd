class_name EnemyBar
extends MeshInstance3D
## The little health bar over a creature's head (owner, Dec 2, F1111: the flat red strip looked "Roblox": "more epic
## and mature"). A small copy of the boss bar's look (BossBar, F1031 "Iron frame"): a dark iron frame with pointed end
## caps and a thin gold rim, a deep blood-red fill with a sheen on top, notches at each quarter. The part a hit takes
## turns pale, waits a moment, then drains away (like the boss bar and the dwarf's own bar).
## One quad drawn by a shader that always faces the camera and draws over walls (like the old bar).

const W := 0.92            ## m, the whole bar with its caps
const H := 0.12            ## m
const GHOST_HOLD := 0.6    ## s the pale part waits after the last hit (BossBar.GHOST_HOLD)
const GHOST_DRAIN := 8.0   ## how fast it then shrinks (BossBar.GHOST_DRAIN)

static var _shader: Shader

var fill := 1.0
var ghost := 1.0
var _hold := 0.0
var _mat: ShaderMaterial


func _init() -> void:
	var q := QuadMesh.new()
	q.size = Vector2(W, H)
	mesh = q
	_mat = ShaderMaterial.new()
	_mat.shader = shader()
	_mat.set_shader_parameter("size", Vector2(W, H))
	_mat.render_priority = 1
	material_override = _mat
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	set_process(false)
	_push()


## The new health fraction. A drop leaves a pale "ghost" part that drains after GHOST_HOLD; healing snaps it.
func set_fill(f: float) -> void:
	f = clampf(f, 0.0, 1.0)
	if f < fill - 0.0001:
		ghost = maxf(ghost, fill)
		_hold = GHOST_HOLD
		set_process(true)
	elif f > fill:
		ghost = f
	fill = f
	_push()


## A pack leader's bar gets a brighter gold rim (its name used to glow gold, F449).
func set_leader(on: bool) -> void:
	_mat.set_shader_parameter("leader", on)


func _process(delta: float) -> void:
	if _hold > 0.0:
		_hold -= delta
		return
	ghost = maxf(fill, ghost - (ghost - fill) * minf(1.0, GHOST_DRAIN * delta) - 0.02 * delta)
	if ghost - fill < 0.002:
		ghost = fill
		set_process(false)
	_push()


func _push() -> void:
	_mat.set_shader_parameter("fill", fill)
	_mat.set_shader_parameter("ghost", ghost)


static func shader() -> Shader:
	if _shader == null:
		_shader = Shader.new()
		_shader.code = CODE
	return _shader


const CODE := """
shader_type spatial;
render_mode unshaded, depth_test_disabled, cull_disabled, shadows_disabled, blend_mix;

uniform float fill = 1.0;
uniform float ghost = 1.0;
uniform vec2 size = vec2(0.92, 0.12);
uniform bool leader = false;

const vec3 IRON = vec3(0.15, 0.14, 0.14);
const vec3 IRON_LIGHT = vec3(0.42, 0.38, 0.33);
const vec3 GOLD = vec3(0.96, 0.78, 0.4);
const vec3 BRONZE = vec3(0.55, 0.42, 0.26);
const vec3 RED = vec3(0.27, 0.013, 0.009);  // F1162 (owner, Dec 5: "too light a red"): the dwarf's own bar's deep red (linear)
const vec3 RED_DARK = vec3(0.085, 0.004, 0.004);
const vec3 GHOST = vec3(1.0, 0.9, 0.78);
const vec3 EMPTY = vec3(0.05, 0.035, 0.035);

void vertex() {
	// face the camera, keep the node's scale
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0),
		vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0), vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0), vec4(0.0, 0.0, 0.0, 1.0));
	MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
}

void fragment() {
	vec2 p = (UV - 0.5) * size;
	p.y = -p.y;
	float hw = size.x * 0.5;
	float hh = size.y * 0.5;
	float cap = hh * 1.6;                       // each pointed end
	float ax = abs(p.x);
	float lim = hh * clamp((hw - ax) / cap, 0.0, 1.0);
	float aa = max(fwidth(p.y), 0.0005);
	float edge = lim - abs(p.y);                // > 0 inside the iron shape
	float outer = smoothstep(-aa, aa, edge);
	if (outer < 0.01) {
		discard;
	}
	// the iron frame: lit from above, a gold rim just inside its outer edge, a black outline
	vec3 col = mix(IRON, IRON_LIGHT, clamp(0.5 + p.y / size.y, 0.0, 1.0) * 0.55);
	float rim = 1.0 - smoothstep(0.0, aa * 1.5, abs(edge - 0.009));
	col = mix(col, leader ? GOLD : BRONZE, rim * (leader ? 0.95 : 0.75));
	col = mix(vec3(0.01), col, smoothstep(0.0, 0.005, edge));
	// a rivet in each cap
	float rv = length(vec2(ax - (hw - cap * 0.55), p.y));
	col = mix(col, mix(BRONZE, GOLD, 0.4), 1.0 - smoothstep(0.009, 0.009 + aa, rv));
	col = mix(col, vec3(0.05), (1.0 - smoothstep(0.0, aa, abs(rv - 0.011))) * 0.6);
	// the bar inside
	float ihw = hw - cap * 0.95;
	float ihh = hh - 0.022;
	float bx = ihw - ax;
	float by = ihh - abs(p.y);
	float inside = smoothstep(-aa, aa, min(bx, by));
	float t = (p.x + ihw) / (2.0 * ihw);        // 0 at the left end, 1 at the right
	float v = p.y / ihh;                          // -1 bottom .. 1 top
	vec3 b = EMPTY;
	if (t < ghost) {
		b = GHOST * (0.85 + 0.15 * v);
	}
	if (t < fill) {
		b = mix(RED_DARK, RED, smoothstep(-1.0, 0.5, v));
		b += vec3(1.0, 0.3, 0.22) * 0.13 * (1.0 - smoothstep(0.0, 0.25, abs(v - 0.62)));  // the sheen
		b *= 0.82 + 0.18 * smoothstep(0.0, 0.04, (fill - t) * 2.0 * ihw);                 // a dark lip at the fill's end
	}
	// notches at each quarter, a shadow under the frame's top edge
	float qd = abs(fract(t * 4.0 + 0.5) - 0.5) / 4.0 * 2.0 * ihw;
	b *= mix(0.45, 1.0, smoothstep(0.0, 0.004, qd - 0.0015));
	b *= mix(0.6, 1.0, smoothstep(0.0, 0.014, ihh - p.y));
	col = mix(col, b, inside);
	ALBEDO = col;
	ALPHA = outer * 0.96;
}
"""
