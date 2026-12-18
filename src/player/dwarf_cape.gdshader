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
vec4 baked_pose(int i){
	int mode=min(2,int(stride));
	float frame=fract(cycle)*16.;
	return mix(drape(i,mode,int(frame),fract(frame)),drape(i,mode+1,int(frame),fract(frame)),stride-float(mode));
}
#include "res://src/art/opening_region.gdshaderinc"
varying float in_cavern;
uniform mat4 to_body;
uniform mat4 to_cape;
uniform mat4 rest_body;
uniform vec4 back;
uniform float tuck;

vec4 sample_pose(int i){
	vec4 p=baked_pose(i);
	if(back.w>.5){
		float row=float(i/29)/25.;
		vec3 q=(to_body*vec4(p.xyz,1.)).xyz;
		vec3 neutral=(rest_body*vec4(p.xyz,1.)).xyz;
		// Hang each column from its actual animated collar pin. Interpolate
		// down the back in body space so turning cannot form a rigid shelf.
		vec3 pin=(to_body*vec4(baked_pose(i%29).xyz,1.)).xyz;
		vec3 bind=(rest_body*vec4(baked_pose(i%29).xyz,1.)).xyz;
		float across=float(i%29)/14.-1.;
		float hem=row*row;
		float loose=smoothstep(.0,.72,row);
		float run=smoothstep(.1,1.65,stride);
		float wave=sin(6.283*cycle+3.*across-5.*row);
		float fold=.014*cos(across*13.+row*1.5)+.006*wave;
		float depth=mix(back.x,back.y,smoothstep(.0,.54,row));
		float contour=depth+.276-.04*across*across+.026*sin(row*6.28);
		float anchor=1.-smoothstep(.0,.36,row);
		vec3 hang=vec3(neutral.x+(pin.x-bind.x)*(1.-loose),
			pin.y-mix(row*(.80+.025*cos(across*3.)),bind.y-neutral.y,run),
			mix(contour,pin.z,anchor)+loose*fold);
		hang.x+=loose*(.13*back.z+.011*wave);
		hang.y+=hem*(.05*abs(back.z)+.027*run*wave);
		hang.z+=hem*(.048+.084*abs(back.z)+.012*wave);
		hang.z+=run*loose*max(0.,neutral.z-contour);
		q=hang;
		p.xyz=(to_cape*vec4(q,1.)).xyz;
	}
	if(tuck>.001){
		float row=float(i/29)/25.;
		vec3 pin=baked_pose(i%29).xyz;
		float bend=smoothstep(.06,.96,row)*tuck;
		p.xyz=mix(p.xyz,pin+(p.xyz-pin)*vec3(.84,.51,.66),bend);
	}
	return p;
}
void vertex(){
	in_cavern=cavern_weight(MODEL_MATRIX[3].xyz);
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
	float fray=smoothstep(.90,1.,UV.y+.017*sin(31.*UV.x));
	ALBEDO*=1.-.23*fray;
	ROUGHNESS=.96;
	if(in_cavern>0.){
		// Woven selvage, hammer-gold thread and a row of worn lozenges.
		vec2 edge=min(UV,1.-UV);
		float hem=min(edge.x*.8,edge.y);
		float braid=abs(fract(UV.x*8.)-.5)*.085;
		float ring=abs(braid+abs(edge.y-.102)-.039);
		float side_ring=abs(abs(fract(UV.y*9.)-.5)*.071+abs(edge.x-.081)-.033);
		float trim=min(abs(hem-.023),min(abs(hem-.044),min(ring,side_ring)));
		float ink=1.-smoothstep(.003,.009+min(.009,fwidth(hem)),trim);
		float weave=sin(UV.x*420.)*cos(UV.y*546.);
		float fray=.82+.13*weave+.12*sin(57.*UV.y+sin(49.*UV.x));
		vec3 wool=ALBEDO*(.87+.1*weave+.17*sin(UV.x*28.+UV.y*4.));
		float woven=1.-smoothstep(.105,.116,min(edge.x,edge.y*.74));
		wool=mix(wool,vec3(.24,.032,.015)*fray*COLOR.rgb,woven*.94);
		wool=mix(wool,vec3(.91,.51,.14)*fray*COLOR.rgb,ink);
		ALBEDO=mix(ALBEDO,wool,in_cavern);
		ROUGHNESS-=.32*ink*in_cavern;
		RIM=.16*in_cavern;
		RIM_TINT=.78;
	}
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
