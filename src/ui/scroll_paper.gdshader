shader_type canvas_item;
// The king's page (F1130): old parchment with blotches, fibres and darkened, ragged edges, drawn in a ColorRect.
// `burn` (style "ember"): the page smoulders into view, a glowing orange edge eating outward from the middle.
// `glow` tints the paper's rim (ghost green, ember orange) and fades to 0 after the opening.

uniform float burn = 1.0;  // 1 = the whole page is there
uniform vec4 glow : source_color = vec4(0.0);
uniform vec2 size = vec2(640.0, 540.0);  // the rect's size in px (so the noise doesn't stretch)

float hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * noise(p);
		p *= 2.03;
		a *= 0.5;
	}
	return v;
}

void fragment() {
	vec2 px = UV * size;
	vec3 col = vec3(0.92, 0.84, 0.66);
	col *= 0.9 + 0.12 * fbm(px * 0.012);                      // big soft blotches
	col *= 0.97 + 0.05 * noise(vec2(px.x * 0.6, px.y * 0.02)); // fibres
	// darker, ragged edges (old paper)
	float edge = min(min(UV.x, 1.0 - UV.x) * size.x, min(UV.y, 1.0 - UV.y) * size.y);
	edge += (fbm(px * 0.05) - 0.5) * 14.0;
	col *= mix(0.55, 1.0, smoothstep(0.0, 26.0, edge));
	col = mix(col, glow.rgb, glow.a * (1.0 - smoothstep(0.0, 40.0, edge)));
	float a = smoothstep(-2.0, 2.0, edge);
	// the ember burn-in: a ragged circle grows from the middle; its rim glows
	float d = length((UV - 0.5) * vec2(size.x / size.y, 1.0)) * 1.25 + (fbm(px * 0.03) - 0.5) * 0.25;
	float b = burn * 1.35;
	float rim = smoothstep(b - 0.08, b, d) * (1.0 - smoothstep(b, b + 0.01, d));
	a *= 1.0 - smoothstep(b - 0.005, b + 0.005, d);
	col = mix(col, vec3(0.25, 0.12, 0.04), smoothstep(b - 0.12, b - 0.03, d) * step(burn, 0.999));  // scorched band
	col += vec3(1.0, 0.45, 0.1) * rim * 2.0 * step(burn, 0.999);
	COLOR = vec4(col, a);
}
