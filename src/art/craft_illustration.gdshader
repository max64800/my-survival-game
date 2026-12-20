shader_type spatial;
render_mode specular_disabled;
uniform sampler2D artwork : source_color, filter_linear_mipmap, repeat_disable;
uniform float span = 1.;
uniform vec2 pan = vec2(0.);

void fragment() {
	// The painted composition fills the viewport. Limit the push-in to its edges.
	vec2 margin = vec2(max(0., (1.-span)*.5));
	vec2 uv = .5 + (SCREEN_UV-.5)*span + clamp(pan,-margin,margin);
	vec3 paint = texture(artwork,uv).rgb;
	ALBEDO = paint * .84;
	EMISSION = paint * .23;
	ROUGHNESS = 1.;
}
