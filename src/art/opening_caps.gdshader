shader_type spatial;
// Only the high caps in scattered drifts catch the cold glow. Stems stay dark.
// Both detail levels use the tuft's root, so the light stays put as they swap.
uniform sampler2D paint : source_color, filter_linear_mipmap;
varying float glow;

void vertex() {
	vec2 root = MODEL_MATRIX[3].xz;
	float drift = sin(dot(root, vec2(0.81, 0.34))) * cos(dot(root, vec2(-0.41, 0.96)));
	float patch = smoothstep(0.42, 0.88, drift);
	glow = smoothstep(0.055, 0.105, VERTEX.y) * patch;
	VERTEX.y *= 1.0 + 0.6 * patch;
}

void fragment() {
	vec3 grain = texture(paint, UV).rgb;
	vec3 cap = mix(COLOR.rgb, vec3(0.82, 0.61, 0.28), glow);
	ALBEDO = grain * cap;
	EMISSION = grain * vec3(0.86, 0.45, 0.12) * glow * glow;
	ROUGHNESS = 0.8;
}
