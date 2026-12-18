shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D rock : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D leaf : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform int finish_type;
varying vec3 local;
varying vec3 axis;
#include "res://src/art/hand_wear.gdshaderinc"
void vertex(){
	local = VERTEX;
	axis = NORMAL;
}
void fragment(){
	vec3 q = local * (finish_type == 0 ? .52 : 2.35);
	vec3 w = pow(abs(axis),vec3(3.0));
	w /= max(.001,w.x+w.y+w.z);
	vec3 tint = texture(rock,q.yz).rgb*w.x + texture(rock,q.zx).rgb*w.y + texture(rock,q.xy).rgb*w.z;
	if(finish_type==2){
		tint=texture(leaf,(local.xy+local.z*vec2(.24,.53))*2.3).rgb;
	}
	float relief = dot(tint, vec3(.28,.55,.17));
	vec3 col=COLOR.rgb*(.66+1.95*tint);
	if(finish_type==0){
		float bed=sin(local.y*17.+2.4*relief+local.x*1.3);
		col*=.83+.19*smoothstep(-.96,.3,bed);
		col*=mix(vec3(.85,.69,.55),vec3(1.13,1.03,.94),smoothstep(-.9,.65,-local.y));
	}
	if(!FRONT_FACING) NORMAL=-NORMAL;
	vec3 dx=dFdx(VERTEX), dy=dFdy(VERTEX);
	vec3 a=cross(dy,NORMAL), b=cross(NORMAL,dx);
	float det=dot(dx,a);
	vec3 gradient=sign(det)*(a*dFdx(relief)+b*dFdy(relief))/max(.0000001,abs(det));
	NORMAL=normalize(NORMAL-gradient*(finish_type==0?.042:.012)/(1.+.055*length(gradient)));
	ALBEDO=col;
	ROUGHNESS=clamp(.86-.5*COLOR.a+.18*(.32-relief),.29,.97);
	METALLIC=finish_type==1?COLOR.a:0.;
	EMISSION=finish_type==2 && COLOR.a>.93 ? col*.85 : vec3(0.);
	hand_wear(local,axis,VERTEX,finish_type==1?2:(finish_type==2?8:4),.68,ALBEDO,ROUGHNESS,NORMAL);
}
