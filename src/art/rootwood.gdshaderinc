// Rootwood staining and shallow carving, with no extra passes.
varying vec3 timber_position;
varying vec3 timber_face;
varying flat float timber_batch;

void dress_wood(vec3 pos, vec3 face, float batch, vec2 uv, vec3 view_pos, int kind, float variant,
		inout vec3 paint_color, inout vec3 normal, inout float rough, inout float spec){
	vec3 n = abs(face);
	vec3 base = paint_color;
	float width = fwidth(uv.x);
	float tone = dot(base, vec3(.34,.54,.12));
	float v = fract(variant + batch*.27);
	// Leave some cool grey in the shadows. Tint the broad planes separately
	// from the dark, resinous sapwood and the freshly cut ends.
	vec3 wood = mix(base,vec3(tone),.27);
	wood *= mix(vec3(.59,.42,.34),vec3(1.,.89,.71),v);
	float relief = tone*.0022;
	if(kind==1){
		wood *= vec3(.56,.59,.72);
		relief *= 1.35;
	} else if(kind==2){
		wood *= vec3(1.55,1.45,1.25);
	} else if(kind==4){
		wood *= vec3(.57,.64,.73);
	} else {
		// Tapered growth lines bending around a pitch pocket.
		vec2 q = fract(uv+vec2(0.,variant))-.5;
		q.x -= (variant-.5)*.39;
		q.y *= 2.25;
		float r = length(q*vec2(1.,.52));
		float wave = uv.x*38.+sin(uv.y*7.+variant*19.)*.69;
		wave += q.x*21.*exp(-r*10.);
		float mark = smoothstep(.79,.99,sin(wave+.45*sin(wave*1.6)));
		float knot = (1.-smoothstep(.02,.048,r)) + .38*(1.-smoothstep(.003,.011,abs(r-.072)));
		float rim = 1.-smoothstep(.025,.095,.5-abs(fract(uv.x)-.5));
		float close_up = 1.-smoothstep(.007,.04,width);
		wood *= 1.+close_up*(rim*.55-mark*.21-knot*.62);
		relief += close_up*(rim*.002-mark*.00065-knot*.001);
		if(kind==3){
			wood *= vec3(.82,.89,1.07);
			wood *= .65+.48*smoothstep(.12,.79,fract(uv.y));
		}
	}
	// Screen derivatives convert the painted height to a view-space normal.
	vec3 dx = dFdx(view_pos), dy = dFdy(view_pos);
	vec3 a = cross(dy,normal), b = cross(normal,dx);
	float det = dot(dx,a);
	vec3 grad = (a*dFdx(relief)+b*dFdy(relief))*sign(det)/max(abs(det),1e-9);
	normal = normalize(normal-grad/(1.+length(grad)*1.8));
	float bevel = smoothstep(.025,.24,1.-max(n.x,max(n.y,n.z)));
	paint_color = wood*(1.+bevel*.30);
	rough = clamp(.89-tone*.24,.68,.94);
	spec = .22;
}
