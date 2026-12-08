// Molten metal (F1060, owner Dec 2: "the lava under that bridge needs a much better look and moving animation";
// F1065: the Forge Foreman's Molten Pour "looks like a carpet"). Glowing orange-yellow metal that slowly churns and
// flows, with dark cooling crust plates drifting on it and bright cracks between them. It works in world space, so
// the pit's 2 x 2 m tiles join into one sea with no seams.
//   flow    the way it drifts (m/s, world x/z)
//   heat    1 = full glow, 0 = cooled dark (the pour fades this)
//   reach   the pour's front: only z (local, 0..1 of the sheet from where it starts) below reach is drawn, with a
//           lumpy, bright leading edge (1 = whole sheet; the pit keeps 1)
//   bubble  how high the surface heaves (m)
shader_type spatial;
render_mode cull_disabled;

uniform vec2 flow = vec2(0.06, 0.025);
uniform float heat : hint_range(0.0, 1.0) = 1.0;
uniform float reach : hint_range(0.0, 1.0) = 1.0;
uniform float bubble = 0.035;
uniform float crust_size = 0.9;   // metres across a crust plate
uniform float crust_cover = 0.5;  // F1251: higher = fewer, smaller crust islands (0.5 old pit; the fresh pour ~0.66)
uniform float glow_gain = 0.75;   // F1251: how brightly it glows (the fresh pour glows harder)
uniform bool vertical = false;    // a falling stream: the pattern runs round it and down it (flow.y m/s)

varying vec3 wpos;

vec2 plane(vec3 w) {
	vec3 m = mod(w, 2048.0);   // (kept small: precision)
	return vertical ? vec2(m.x + m.z, w.y) : m.xz;
}

// (hashes without sin: sin of big numbers goes blocky far from the world's middle)
float h2(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

vec2 h22(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.xx + q.yz) * q.zy);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1, 0)), u.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), u.x), u.y);
}

float fbm(vec2 p) {
	float s = 0.0;
	float a = 0.5;
	for (int k = 0; k < 4; k++) {
		s += a * noise(p);
		p = p * 2.03 + vec2(1.7, 9.2);
		a *= 0.5;
	}
	return s;
}

// Crust plates: distance to the nearest crack (the edge between two cells), and the cell's own random number.
vec2 cells(vec2 p, float t) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	float d1 = 8.0;
	float d2 = 8.0;
	float id = 0.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 g = vec2(float(x), float(y));
			vec2 o = h22(i + g);
			o = 0.5 + 0.35 * sin(t * 0.35 + 6.2831 * o);   // the plates wander a little
			float d = length(g + o - f);
			if (d < d1) {
				d2 = d1;
				d1 = d;
				id = h2(i + g);
			} else if (d < d2) {
				d2 = d;
			}
		}
	}
	return vec2(d2 - d1, id);
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec2 p = plane(wpos) - flow * TIME;
	float b = fbm(p * 0.8 + vec2(0.0, TIME * 0.15)) - 0.5;
	VERTEX.y += b * bubble * 2.0;
}

void fragment() {
	vec2 p = plane(wpos) - flow * TIME;
	// churning: the metal is warped by slow noise, so its bright streaks swirl as it flows
	vec2 warp = vec2(fbm(p * 0.5 + TIME * 0.04), fbm(p * 0.5 + vec2(5.2, 1.3) - TIME * 0.035));
	float melt = fbm(p * 1.1 + warp * 2.5);
	// crust: dark islands of cooling slag drifting on it (blobby, not tiles), cracked into plates
	float isl = fbm(p * 0.55 / crust_size + warp * 0.8 + vec2(3.1, 7.7));
	float crust = smoothstep(crust_cover, crust_cover + 0.06, isl);
	vec2 c = cells(p * 1.6 / crust_size + warp, TIME);
	float crack = 1.0 - smoothstep(0.015, 0.07, c.x);
	float rim = smoothstep(crust_cover - 0.08, crust_cover, isl) * (1.0 - crust);          // the hot rim round each island
	// colours: deep red, orange, a little yellow only in the hottest streaks
	vec3 deep = vec3(0.35, 0.025, 0.004);
	vec3 orange = vec3(0.9, 0.2, 0.012);
	vec3 yellow = vec3(1.0, 0.5, 0.08);
	float hot = clamp(melt * 1.8 - 0.5, 0.0, 1.0);
	vec3 glow = mix(deep, orange, smoothstep(0.05, 0.55, hot));
	glow = mix(glow, yellow, smoothstep(0.72, 1.0, hot) * 0.8);
	glow = mix(glow, yellow, rim * 0.5);
	// the slag: near-black, its cracks glowing dull red
	vec3 slag = vec3(0.045, 0.032, 0.028) * (0.8 + 0.4 * c.y);
	vec3 crack_e = deep * 1.3 * crack;
	// slow breathing: the whole surface brightens and dims a little
	float pulse = 0.85 + 0.15 * sin(TIME * 1.3 + fbm(p * 0.3) * 6.0);
	vec3 e = mix(glow, crack_e, crust) * pulse;
	if (reach < 0.999) {
		// the pour's front: a lumpy edge rolling forward, hotter right at the lip
		float front = reach + (noise(vec2(UV.x * 9.0, TIME * 0.7)) - 0.5) * 0.06;
		if (UV.y > front) {
			discard;
		}
		float lip = 1.0 - smoothstep(0.0, 0.05, front - UV.y);
		e = mix(e, yellow, lip * 0.8);
	}
	ALBEDO = mix(glow * 0.08, slag, crust);
	ROUGHNESS = mix(0.3, 0.85, crust);
	METALLIC = 0.0;
	SPECULAR = 0.5;
	EMISSION = e * glow_gain * heat;
	// cooled: it all goes dark slag
	ALBEDO = mix(vec3(0.06, 0.045, 0.04), ALBEDO, heat);
}
