shader_type spatial;
render_mode cull_disabled;
uniform sampler2D painted : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D baked_normal : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2DArray surface_grain : filter_linear_mipmap, repeat_enable;
uniform vec3 tint : source_color = vec3(1.0);
uniform float surface_kind;
uniform float normal_depth;
uniform float rough;
varying vec3 local;
varying vec3 face;
void vertex() {
	local = VERTEX;
	face = NORMAL;
}
void fragment() {
	vec3 c = texture(painted, UV).rgb * tint;
	vec3 w = pow(abs(face), vec3(4.0));
	w /= max(0.0001, w.x+w.y+w.z);
	vec3 p = local * (surface_kind==1.0 ? 3.3 : 6.0);
	float grain = dot(w, vec3(texture(surface_grain, vec3(p.zy,surface_kind)).r,
		texture(surface_grain, vec3(p.xz,surface_kind)).r, texture(surface_grain, vec3(p.xy,surface_kind)).r));
	float cavity = smoothstep(0.22,0.69,grain);
	// Broader marks stay visible as the creature retreats from the camera.
	float mottling = smoothstep(.23,.75, grain + .12*sin(17.*local.y + 8.*local.x));
	float rim = pow(1.0-clamp(abs(dot(NORMAL, VIEW)),0.0,1.0),3.0);
	float luma = dot(c,vec3(.3,.56,.14));
	// Rock plates catch light on chipped rims. Shells have copper flecks in
	// their existing painted scratches. Leathery wings keep their thin veins.
	vec3 edge = vec3(.20,.098,.038);
	if (surface_kind == 1.0) {
		float nick = smoothstep(.60,.8,grain) * smoothstep(.14,.38,luma);
		float stratum = abs(fract(dot(local,vec3(1.5,4.2,-1.2))+.38*grain)-.5);
		float seam = (1.-smoothstep(.015,.067,stratum))*mottling;
		c = c*(.56+.62*cavity) + vec3(.50,.265,.081)*nick;
		c += vec3(.32,.14,.046)*seam;
		edge = vec3(.36,.185,.072);
	} else if (surface_kind == 3.0) {
		c *= mix(vec3(.56,.46,.58),vec3(1.3,1.08,.92),mottling);
		edge = vec3(.38,.125,.086);
		BACKLIGHT = c * .24;
	} else {
		c *= .65+.57*mottling;
		edge = vec3(.17,.11,.045);
	}
	ALBEDO = c + edge * rim * (.38+cavity);
	NORMAL_MAP = texture(baked_normal, UV).rgb;
	NORMAL_MAP_DEPTH = normal_depth;
	ROUGHNESS = clamp(rough+.26*(.55-grain),.25,.96);
	RIM = .21;
	RIM_TINT = .76;
}
