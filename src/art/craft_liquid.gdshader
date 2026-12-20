shader_type spatial;
render_mode cull_disabled;

uniform vec4 broth : source_color = vec4(.48, .23, .09, 1.);
uniform vec4 cream : source_color = vec4(.88, .64, .31, 1.);
uniform float agitation : hint_range(0., 1.) = 0.;
uniform float foam : hint_range(0., 1.) = 0.;
uniform float heat : hint_range(0., 1.) = .6;
uniform vec2 driver = vec2(0.0, 0.4);
uniform float wake : hint_range(0., 1.) = 0.;
uniform bool brew = false;

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	vec2 w = f*f*(3.-2.*f);
	return mix(mix(hash(i), hash(i+vec2(1,0)),w.x),
	           mix(hash(i+vec2(0,1)),hash(i+1.),w.x),w.y);
}

vec2 cells(vec2 p) {
	vec2 g = floor(p), f = fract(p);
	float d = 2., second = 2.;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 n = vec2(float(x),float(y));
			float seed = hash(g+n);
			vec2 at = n + .5 + .36*sin(seed*24. + vec2(.0, 2.2) + TIME*.23);
			float v = length(at-f);
			second = min(second,max(d,v));
			d = min(d,v);
		}
	}
	return vec2(d,second-d);
}

void fragment() {
	vec2 p = UV*2.-1.;
	float r = length(p);
	if (r > .997) { discard; }
	float clock = TIME*(.28+agitation*.65);
	float a = atan(p.y,p.x) - clock*(1.12-.69*r);
	vec2 flow = vec2(cos(a),sin(a))*r;
	vec2 curl = vec2(noise(flow*5.+clock*.28),noise(flow*5.+13.-clock*.24));
	vec2 local = p - driver;
	float d = length(local);
	float liquid_wake = sin(d*47. - TIME*7. + curl.x*2.) * exp(-d*6.) * wake;
	vec2 w = flow*6.8 + curl*.88 + vec2(liquid_wake*.69,-liquid_wake*.43);
	float stock = noise(w)*.57 + noise(w*2.35)*.28 + noise(w*6.5)*.15;
	float stretch = noise(vec2(a*5.09-r*10.0+curl.x*2.9, r*27.0-curl.y*2.3));
	float oil = smoothstep(.47,.80,stretch) * (.41 + stock*.62);
	float rib = sin(r*38.-TIME*3.7+curl.x*8.5+a*2.);
	float glint = pow(max(0.,rib),13.) * smoothstep(.30,.74,noise(w*1.9));
	float rim = smoothstep(.93,.993,r);
	vec2 bubbles = cells(flow*33.+curl*1.27);
	float patch = smoothstep(.74-foam*1.02,.98-foam*.94,noise(flow*7.+curl*2.4));
	float froth = max(rim*heat*.45, patch*smoothstep(.28,.86,foam));
	if (brew) {
		float ring = smoothstep(.63,.95,r);
		froth = max(froth,ring*foam);
		froth *= 1.-.57*exp(-d*6.)*wake;
	} else {
		oil += smoothstep(.57,.73,stock)*.42;
	}
	// Small beads gather against the rim and break in the moving wake.
	float head = smoothstep(.82,.98,r) * smoothstep(.08,.31,bubbles.y);
	float beads = (1.-smoothstep(.075,.144,bubbles.x))*smoothstep(.49,.72,stock);
	froth = max(froth, head * (brew ? .92 : .43));
	float shine = pow(max(0., liquid_wake), 2.0);
	vec3 fluid = broth.rgb*(.61+.67*stock) + cream.rgb*(oil*.27+glint*.11*heat+shine*.34);
	vec3 froth_color = cream.rgb*(.34 + .66*smoothstep(.028,.22,bubbles.y)) + glint*.05;
	ALBEDO = mix(fluid*(1.-rim*.17),froth_color,froth) + cream.rgb*beads*.33;
	vec2 slope = (curl-.5)*.14+vec2(rib,-rib)*.071 + normalize(local+vec2(.0001))*liquid_wake*.42;
	NORMAL_MAP = vec3(slope*.5+.5,1.);
	ROUGHNESS = mix(.29+stock*.11,.72,froth);
	SPECULAR = .31;
}
