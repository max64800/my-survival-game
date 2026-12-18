shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D mottling : source_color, repeat_enable, filter_linear_mipmap;
varying vec3 local;
void vertex(){ local=VERTEX; }
void fragment(){
	if(!FRONT_FACING) NORMAL=-NORMAL;
	vec2 q=vec2(local.z+.71*local.x,local.y-.56*local.x);
	float grain=texture(mottling,q*3.7).g;
	float stria=sin(6.283*UV.x*6.+grain*5.+UV.y*18.);
	float line=smoothstep(.71,.98,stria);
	vec3 base=COLOR.rgb;
	float stain=smoothstep(.03,.27,grain+.13*stria);
	base*=.46+grain*1.48+.12*stria;
	base*=mix(vec3(.61,.34,.29),vec3(1.),stain);
	base=mix(base,base*vec3(.72,.46,.38),line*.36);
	base*=.71+.32*smoothstep(-.81,.69,(INV_VIEW_MATRIX*vec4(NORMAL,0.)).y);
	ALBEDO=base;
	ROUGHNESS=clamp(COLOR.a+.065*line,.27,.86);
	SPECULAR=.32;
}
