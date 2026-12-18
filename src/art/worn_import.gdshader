shader_type spatial;
render_mode cull_disabled;
#include "res://src/art/hand_wear.gdshaderinc"
uniform sampler2D paint_tex:source_color,hint_default_white,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D surface_tex:hint_normal,filter_linear_mipmap_anisotropic,repeat_enable;
uniform vec4 dye:source_color=vec4(1.);
uniform vec3 uv_scale=vec3(1.);
uniform vec3 uv_offset;
uniform bool tinted;
uniform float matte;
uniform float shine;
uniform float metal;
uniform float depth=0.;
uniform bool use_packed=false;
uniform sampler2D packed_map:hint_default_white,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D light_map:source_color,hint_default_black,filter_linear_mipmap_anisotropic,repeat_enable;
uniform vec3 light_tint:source_color;
uniform float power=0.;
uniform bool additive=false;
uniform int medium_id;
varying vec3 local_pos;
varying vec3 local_face;
void vertex(){
	local_pos=VERTEX;
	local_face=NORMAL;
	UV=UV*uv_scale.xy+uv_offset.xy;
}
void fragment(){
	ALBEDO=dye.rgb*texture(paint_tex,UV).rgb;
	if(tinted) ALBEDO*=COLOR.rgb;
	ROUGHNESS=matte;
	METALLIC=metal;
	SPECULAR=shine;
	if(use_packed){
		vec2 rm=texture(packed_map,UV).gb;
		ROUGHNESS*=rm.x;
		METALLIC*=rm.y;
	}
	if(power>0.){
		vec3 glow=texture(light_map,UV).rgb;
		EMISSION=(additive?light_tint+glow:light_tint*glow)*power;
	}
	if(depth!=0.){
		NORMAL_MAP=texture(surface_tex,UV).rgb;
		NORMAL_MAP_DEPTH=depth;
	}
	hand_wear(local_pos,local_face,VERTEX,medium_id,1.,ALBEDO,ROUGHNESS,NORMAL);
}
