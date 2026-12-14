// Each texture row is a full V3 cloth pose in chest space. Blend through
// neighbouring phase samples first, then between adjacent movement cycles.
shader_type spatial;
render_mode cull_disabled;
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
}
