shader_type spatial;
uniform vec3 tint : source_color;
uniform float seed_angle;
varying vec3 rock;
void vertex() {
	rock = VERTEX;
}
float fault(vec2 p, float tilt) {
	float cut = p.x + p.y * tilt;
	cut += .052 * abs(fract(p.y * 3.2 + seed_angle) - .5) * 3.2;
	cut += .028 * abs(fract(p.y * 8.4) - .5);
	return 1. - smoothstep(.007,.033,abs(cut));
}
void fragment() {
	vec2 p = rock.xz + rock.y * vec2(.14,.23);
	p.x += .19*sin(seed_angle);
	float seam = fault(p,.51);
	seam = max(seam, fault(p + vec2(.026,0),-.73) * smoothstep(.02,.12,p.y));
	float fleck = sin(dot(rock,vec3(57.,-13.,29.)) + sin(rock.z*28.)*2.);
	float face = .5+.5*sin(dot(NORMAL,vec3(8.,11.,9.)));
	float vein = 1.-smoothstep(.009,.034,abs(p.y+.3*p.x+.28+.021*fleck));
	float grain = .86 + .07 * fleck + .07 * sin(rock.x*35.+rock.z*22.);
	vec3 body = mix(tint*tint*.31,tint*.96,face)*grain;
	vec3 mineral = mix(body,vec3(.71,.42,.14),vein*.51);
	ALBEDO = mix(mineral,body*.12,seam);
	ROUGHNESS = .32+.22*face+.21*seam;
	METALLIC = .12 + vein*.31;
	EMISSION = ALBEDO*.29 + tint*.055*face;
}
