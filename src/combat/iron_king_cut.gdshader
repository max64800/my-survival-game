// One broken half of the Iron King's shield (F981 phase 2): the shield's own model and picture, with everything on
// the other side of a jagged line through its middle cut away.
shader_type spatial;

uniform sampler2D tex : source_color, filter_linear_mipmap;
uniform vec4 tint : source_color = vec4(1.0);
uniform float side = 1.0;

varying vec3 local;

void vertex() {
	local = VERTEX;
}

void fragment() {
	// a jagged crack (not a straight cut): the line wanders as it goes up the shield
	float crack = 0.03 * sin(local.y * 40.0) + 0.02 * sin(local.y * 97.0 + 1.3);
	if ((local.x - crack) * side < 0.0) {
		discard;
	}
	vec4 c = texture(tex, UV) * tint;
	ALBEDO = c.rgb;
	ROUGHNESS = 0.7;
	METALLIC = 0.6;
}
