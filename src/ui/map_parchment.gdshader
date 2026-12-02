shader_type canvas_item;
// The map's paper (F1127, owner Dec 2: "a hand-drawn parchment map"). Draws one biome's 4 depth pages on top of
// each other: the depth you look at in strong ink, the others faint underneath. Each page is MapData's picture
// (1 px = 1 m; open cave = light, rock = dark, unseen = clear). Open cave gets a light wash, rock gets pen
// hatching, and an ink line runs where they meet. Old paper: blotches, fibres and burnt edges.

uniform sampler2D floor0 : filter_linear, repeat_disable;
uniform sampler2D floor1 : filter_linear, repeat_disable;
uniform sampler2D floor2 : filter_linear, repeat_disable;
uniform sampler2D floor3 : filter_linear, repeat_disable;
uniform int floors = 4;
uniform int focus = 0;
uniform float page_m = 500.0;  // the page's width in metres

// (no sin(): on the graphics card it loses accuracy far from the page's corner and the paper shows squares)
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

vec4 page(int f, vec2 uv) {
	if (f == 0) return texture(floor0, uv);
	if (f == 1) return texture(floor1, uv);
	if (f == 2) return texture(floor2, uv);
	return texture(floor3, uv);
}

// One depth page drawn over `col` with strength `w` (1 = the depth you look at).
vec3 draw_page(vec3 col, int f, vec2 uv, vec2 m, float w, float px_per_m) {
	vec4 c = page(f, uv);
	float seen = smoothstep(0.25, 0.75, c.a + (noise(m * 0.25) - 0.5) * 0.5);  // (a ragged, sketchy edge)
	if (seen <= 0.001) {
		return col;
	}
	vec3 rgb = c.rgb / max(c.a, 0.001);  // (unseen is clear black: undo its darkening at the edge of what you saw)
	float o = clamp((dot(rgb, vec3(0.3333)) - 0.37) / 0.40, 0.0, 1.0);  // 0 = rock, 1 = open
	// pen hatching on rock, only when zoomed in enough to see the lines (else it shimmers)
	float h = abs(fract((m.x + m.y) / 1.7) - 0.5);
	float hatch = (1.0 - smoothstep(0.07, 0.17, h)) * smoothstep(1.2, 3.0, px_per_m) * w;
	vec3 rock = mix(vec3(0.60, 0.49, 0.34), vec3(0.36, 0.24, 0.13), hatch * 0.65);
	vec3 open = vec3(0.94, 0.88, 0.73);
	vec3 drawn = mix(rock, open, smoothstep(0.35, 0.65, o));
	// the ink line where rock meets open cave (about 2 screen px wide at every zoom), pen pressure varies
	float dist_px = abs(o - 0.5) / max(fwidth(o), 0.0001);
	float ink = 1.0 - smoothstep(0.9, 2.2, dist_px);
	ink *= 0.75 + 0.25 * noise(m * 0.6);
	drawn = mix(drawn, vec3(0.20, 0.12, 0.05), ink);
	return mix(col, drawn, seen * w);
}

void fragment() {
	vec2 m = UV * page_m;  // metres on the page
	float px_per_m = 1.0 / max(fwidth(m.x), 0.0001);
	float n = fbm(m * 0.05);
	vec3 paper = vec3(0.78, 0.67, 0.49) * (0.88 + 0.16 * n) - 0.035 * noise(m * 0.9 + 3.0);
	float stain = smoothstep(0.58, 0.74, fbm(m * 0.013 + 7.0));
	paper = mix(paper, paper * vec3(0.82, 0.72, 0.58), stain * 0.55);
	vec3 col = paper;
	// a little wobble, as if drawn by hand
	vec2 wob = vec2(noise(m * 0.3), noise(m * 0.3 + 31.0)) - 0.5;
	vec2 uv = UV + wob * (0.9 / page_m);
	for (int f = 0; f < 4; f++) {
		if (f >= floors || f == focus) {
			continue;
		}
		float w = abs(f - focus) <= 1 ? 0.33 : 0.17;
		col = draw_page(col, f, uv, m, w, px_per_m);
	}
	col = draw_page(col, focus, uv, m, 1.0, px_per_m);
	// burnt, darkened edges
	vec2 e = min(UV, 1.0 - UV) * page_m;
	float edge = min(e.x, e.y);
	float burn = 1.0 - smoothstep(1.5, 14.0 + 12.0 * n, edge);
	col = mix(col, vec3(0.24, 0.14, 0.06), burn * 0.85);
	COLOR = vec4(col, 1.0);
}
