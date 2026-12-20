shader_type spatial;
render_mode unshaded, blend_mul, depth_draw_never;
uniform float heat = 0.;
uniform bool spit;
varying vec3 local;
void vertex(){local = VERTEX;}
float hash(vec3 p){
	p = fract(p*.1031);
	p += dot(p,p.yzx+33.33);
	return fract((p.x+p.y)*p.z);
}
float grain(vec3 p){
	vec3 i=floor(p),f=fract(p);
	f=f*f*(3.-2.*f);
	vec2 v=vec2(0.);
	for(int j=0;j<2;j++){
		vec3 a=i+vec3(0,0,float(j));
		v[j]=mix(mix(hash(a),hash(a+vec3(1,0,0)),f.x),mix(hash(a+vec3(0,1,0)),hash(a+vec3(1,1,0)),f.x),f.y);
	}
	return mix(v.x,v.y,f.z);
}
void fragment(){
	float n=.55*grain(local*10.)+.28*grain(local*39.)+.17*grain(local*125.);
	float charred=smoothstep(.44,.79,n+.14*heat);
	if(spit) charred=max(charred,.78*smoothstep(.78,.98,sin(local.x*76.+n*4.)));
	ALBEDO=mix(vec3(.97,.89,.73),vec3(.19,.055,.031),charred*(.52+.47*heat));
}
