// Weather stone in place. Follow each block's painted UVs for small pits,
// the building for runoff, and the piece's own axes for the inlaid frieze.
uniform float hewn = 0.0;
varying vec3 hewn_local;
varying vec3 hewn_world;

vec3 hewn_color(vec3 paint, vec3 normal_world, out float copper) {
	vec3 p = hewn_world;
	float chisel = sin(37.0 * p.y + 8.0 * sin(11.0 * (p.x+p.z)) + 3.0 * sin(p.x*26.0-p.z*19.0));
	float runoff = sin(p.x*4.1+p.z*5.2+sin(0.83*p.y)) * cos(p.x*2.9-p.z*4.9+0.15*p.y);
	float damp = smoothstep(0.32, 0.84, runoff+0.11*chisel);
	vec3 stone = paint * (1.04 + 0.085*chisel + 0.18*runoff);
	stone = mix(stone, stone * vec3(0.51,0.75,0.4) + vec3(0.012,0.014,0.001), damp * 0.86);
	// Broken, hammered copper diamonds just under the wall coping.
	float h = hewn_local.y-1.98;
	float tooth = abs(fract(hewn_local.x*3.0+0.5)-0.5)*0.205;
	float line = min(abs(abs(h)-0.123),abs(tooth+abs(h)-0.084));
	float brass = (1.0-smoothstep(0.006,0.017,line))*smoothstep(-0.95,-0.4,runoff+chisel*0.4);
	float band = (1.0-smoothstep(0.138,0.155,abs(h)))*(1.0-abs(normal_world.y));
	stone = mix(stone, mix(stone*0.35, vec3(0.59,0.285,0.095)*(0.91+0.21*chisel),brass), band);
	copper = brass * band;
	if (hewn > 1.5) {
		// Match the round opening in Pieces. Keep the joints between blocks.
		vec2 axis = hewn_local.xy - vec2(0.0, 0.70);
		float radius = length(axis);
		float dist = abs(radius-0.876);
		float ring = 1.-smoothstep(.083,.091,dist);
		float arc = fract(atan(axis.y,axis.x) * (20.0 / TAU)+.5)-.5;
		float gap = smoothstep(.44,.49,abs(arc));
		float rivet = 1.-smoothstep(.019,.027,length(vec2(arc*.275, radius-.876)));
		float rim = 1.-smoothstep(.006,.013,abs(dist-.061));
		vec3 stone_patina = mix(vec3(.32,.095,.027),vec3(.074,.146,.086),damp);
		vec3 hammered = stone_patina * (.76+.15*chisel) + paint*.33;
		hammered = mix(hammered,vec3(.82,.46,.145),max(rim,rivet));
		stone = mix(stone,hammered*(1.-.84*gap),ring);
		copper = max(copper,ring*(1.-gap));
	}
	return stone;
}
