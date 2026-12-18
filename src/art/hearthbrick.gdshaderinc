varying vec3 clay_pos;
varying vec3 clay_face;

// Use the hand-painted value as relief. Take derivatives before material branches.
void fire_clay(vec2 style, vec3 view_pos, inout vec3 paint, inout vec3 normal,
		inout float rough, inout float shine) {
	float value = dot(paint, vec3(.30,.57,.13));
	vec2 slope = vec2(dFdx(value), dFdy(value));
	vec3 x = dFdx(view_pos), y = dFdy(view_pos);
	int kind = int(style.x);
	if (kind < 0) return;
	float edge = 1. - max(max(abs(clay_face.x),abs(clay_face.y)),abs(clay_face.z));
	float wear = smoothstep(.025,.22,edge) * (.52+.48*clay_face.y);
	float rise = smoothstep(0.,.24,clay_pos.y);
	float flash = sin(dot(clay_pos,vec3(3.8,7.1,4.6))+style.y*5.);
	float variation = .87 + .2*style.y + .065*flash;
	rough = .87;
	shine = .19;
	if (kind == 0 || kind == 3) {
		// Cooler iron-rich shadows under the arrises, light buff slip on exposed edges.
		vec3 clay = mix(paint,vec3(value),.24);
		clay *= kind == 0 ? vec3(.56,.49,.54) : vec3(.43,.40,.51);
		paint = clay * variation * mix(.70,1.,rise) + vec3(.088,.045,.023)*wear;
		rough = .81 - wear*.16;
	} else if (kind == 1) {
		paint = mix(paint,vec3(value),.48) * vec3(.42,.43,.47)*variation + .063*wear;
	} else if (kind == 2) {
		paint = mix(paint,vec3(value),.74)*vec3(.113,.094,.09);
	} else if (kind == 4) {
		paint = mix(paint,vec3(value),.2)*vec3(.40,.33,.26) + vec3(.21,.106,.043)*wear;
	} else if (kind == 5) {
		paint = paint*vec3(.67,.74,1.23)*variation + vec3(.018,.065,.048)*wear;
		rough = .68;
	} else {
		paint = paint*vec3(.54,.46,.43) + vec3(.19,.102,.041)*wear;
		shine = .43;
		rough = .47;
	}
	vec3 a = cross(y,normal), b = cross(normal,x);
	float det = dot(x,a);
	vec3 grad = (a*slope.x+b*slope.y)*sign(det)/max(abs(det),.0000001);
	normal = normalize(normal - grad*min(.003,.16/max(.001,length(grad))));
}
