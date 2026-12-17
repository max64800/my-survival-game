// Each texture row is a full V3 cloth pose in chest space. Blend through
// neighbouring phase samples first, then between adjacent movement cycles.
shader_type spatial;
render_mode cull_disabled;
global uniform vec4 ember_keep;
uniform sampler2D cloth : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D poses : filter_nearest, repeat_disable;
uniform float cycle;
uniform float stride;
uniform vec4 ground;
uniform vec3 up;

vec4 drape(int i, int mode, int step_id, float t) {
	return mix(texelFetch(poses,ivec2(i,16*mode+step_id),0),
		texelFetch(poses,ivec2(i,16*mode+(step_id+1)%16),0),t);
}
vec4 sample_pose(int i){
	int mode=min(2,int(stride));
	float frame=fract(cycle)*16.;
	return mix(drape(i,mode,int(frame),fract(frame)),drape(i,mode+1,int(frame),fract(frame)),stride-float(mode));
}
void vertex(){
	int i=VERTEX_ID;
	vec4 p=sample_pose(i);
	vec3 across=sample_pose(i+(i%29==28?0:1)).xyz-sample_pose(i-(i%29==0?0:1)).xyz;
	vec3 down=sample_pose(min(i+29,725+i%29)).xyz-sample_pose(max(i-29,i%29)).xyz;
	VERTEX=p.xyz+up*max(0.,.008-dot(ground,vec4(p.xyz,1.)));
	NORMAL=normalize(cross(down,across));
	COLOR=vec4(vec3(p.w),1.);
}
void fragment(){
	ALBEDO=texture(cloth,UV).rgb*COLOR.rgb;
	ROUGHNESS=.96;
	if(ember_keep.w>.5){
		float local=1.-smoothstep(.79,1.,length((NODE_POSITION_WORLD-ember_keep.xyz-vec3(0.,6.8,9.))/vec3(26.61,11.57,30.92)));
		float hem=min(min(UV.x,1.-UV.x),1.-UV.y);
		float seam=1.-smoothstep(.004,.009,abs(hem-.045));
		float thread=.5+.5*cos((UV.x+UV.y)*275.);
		float close=1.-smoothstep(.002,.012,length(fwidth(UV)));
		float nap=sin(UV.x*334.)*sin(UV.y*417.)*close;
		vec3 weave=ALBEDO*(.93+.14*nap+.07*cos(35.*UV.y+sin(19.*UV.x)));
		weave=mix(weave,vec3(.39,.235,.086)*COLOR.rgb,seam*(.48+.43*thread*close));
		ALBEDO=mix(ALBEDO,weave,local);
		ROUGHNESS-=local*(.058+.17*seam);
	}
}
