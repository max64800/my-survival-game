varying vec3 rock_pos;
varying vec3 rock_face;

// The old paint provides the high-frequency detail. A soft mineral bed follows
// the hewn block in object space and fades away before it can alias.
void hew(vec2 style, vec3 v, inout vec3 paint, inout vec3 normal,
		inout float rough, inout float shine) {
	float value = dot(paint,vec3(.26,.63,.11));
	vec3 x = dFdx(v), y = dFdy(v);
	vec2 slope = vec2(dFdx(value),dFdy(value));
	float scale = max(length(x),length(y));
	int kind = int(style.x);
	if (kind < 0) return;
	vec3 f = abs(rock_face);
	float edge = smoothstep(.015,.21,1.-max(f.x,max(f.y,f.z)));
	float lip = edge * (.63+.37*rock_face.y);
	float seed = style.y;
	if (kind <= 2 || kind == 5) {
		float grain = dot(rock_pos,vec3(4.6,27.,-6.3)) + 9.*seed + value*2.8;
		float vein = smoothstep(.72,.99,sin(grain))*(1.-smoothstep(.008,.033,scale));
		float dry = smoothstep(-.04,.39,rock_pos.y+.042*sin(grain*.4));
		vec3 tint = kind == 1 ? vec3(.71,.66,.62) : vec3(.48,.586,.73);
		if (kind == 5) tint = vec3(.36,.47,.62);
		paint = mix(vec3(value),paint,.55) * tint * (.90+.19*seed);
		paint *= mix(vec3(.57,.68,.65),vec3(1.),dry);
		paint += paint*(.115*vein+.32*(value-.24)) + vec3(.097,.093,.083)*lip;
		rough = .89 - .14*lip;
		shine = .19;
		vec3 a = cross(y,normal), b = cross(normal,x);
		float det = dot(x,a);
		vec3 grad = sign(det)*(slope.x*a+slope.y*b)/max(abs(det),.0000001);
		normal = normalize(normal-grad*min(.009,.24/max(.001,length(grad))));
	} else if (kind == 3) {
		paint *= vec3(.60,.49,.43);
		paint += lip*vec3(.093,.046,.021);
		rough = .78;
		shine = .2;
	} else {
		paint = mix(paint*vec3(1.08,.92,.75),vec3(.041,.104,.088),.26*(1.-smoothstep(.045,.23,value)));
		paint += vec3(.25,.13,.048)*lip;
		rough = .48;
		shine = .44;
	}
}
