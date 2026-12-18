// Pale cave grass and small ferns (owner, cave-life plan batch 1): they lean away from every dwarf walking through
// them and spring back after (the bend itself: bend.gdshaderinc, shared with the little mushrooms).
shader_type spatial;
render_mode cull_disabled, world_vertex_coords;

#include "res://src/art/bend.gdshaderinc"

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap;
uniform float use_normal = 0.0;
uniform float tinted = 1.0;         // 1 = multiply by each plant's colour

varying float opening_fern;
varying float tip;

void vertex() {
	opening_fern = INSTANCE_CUSTOM.b * tinted;
	vec3 axis = MODEL_MATRIX[1].xyz;
	tip = smoothstep(0.46, 0.99, dot(VERTEX - MODEL_MATRIX[3].xyz, axis) / max(0.001, plant_height * dot(axis, axis)));
	VERTEX += bend_offset(VERTEX, MODEL_MATRIX[3].xyz, MODEL_MATRIX[1].xyz, TIME);
}

void fragment() {
	vec3 paint = texture(albedo_tex, UV).rgb;
	vec3 c = paint * mix(vec3(1.0), COLOR.rgb, tinted);
	if (use_normal > 0.5) {
		NORMAL_MAP = texture(normal_tex, UV).rgb;
	}
	if (opening_fern > 0.0) {
		vec3 leaf = mix(vec3(0.12, 0.24, 0.067), vec3(0.71, 0.58, 0.18), tip);
		c = mix(c, leaf * paint, opening_fern);
		EMISSION = vec3(0.048, 0.064, 0.021) * tip * opening_fern;
	}
	// Pigment gathers at the ribs, with desaturated cut edges.
	float veins=smoothstep(.14,.44,c.g);
	ALBEDO = c*mix(.89,1.06,veins)+vec3(.012,.008,.002)*veins;
	ROUGHNESS = 0.85;
	SPECULAR = 0.25;
	BACKLIGHT = c * 0.4 * tinted;  // thin blades and leaves let the lantern light shine through (not bark)
}
