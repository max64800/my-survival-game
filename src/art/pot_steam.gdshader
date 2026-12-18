shader_type spatial;
render_mode unshaded,blend_mix,cull_disabled,depth_draw_never;
#include "res://src/art/see_through.gdshaderinc"
void vertex(){
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(INV_VIEW_MATRIX[0].xyz*length(MODEL_MATRIX[0].xyz),0.),
		vec4(MODEL_MATRIX[1].xyz,0.),vec4(INV_VIEW_MATRIX[2].xyz,0.),MODEL_MATRIX[3]);
}
void fragment(){
	if(see_cut(VERTEX,VIEW_MATRIX,PROJECTION_MATRIX,CAMERA_POSITION_WORLD,FRAGCOORD.xy)) discard;
	float h=1.-UV.y;
	float density=0.;
	for(int i=0;i<3;i++){
		float phase=float(i)*2.094;
		float t=fract(TIME*.37+float(i)/3.);
		float x=UV.x-.5+.13*sin(phase+3.1*t)+h*.19*sin(h*8.-TIME*2.+phase);
		float cloud=length(vec2(x/(.104+t*.21),(h-.068-.75*t)/(.18+.16*t)));
		density+=(1.-smoothstep(.02,1.,cloud))*sin(t*3.14159);
	}
	ALBEDO=vec3(.79,.735,.639);
	ALPHA=.31*density*smoothstep(.0,.087,h)*(1.-smoothstep(.59,.99,h));
}
