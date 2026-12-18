shader_type spatial;
#include "res://src/art/see_through.gdshaderinc"
#include "res://src/art/rootwood.gdshaderinc"
uniform sampler2D paint : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 stain = vec3(1.);
uniform float variant;
uniform int kind;
uniform bool projected;

#ifdef JOIN_INLAY
#include "res://src/art/workshop_inlay.gdshaderinc"
#endif
#include "res://src/art/hand_wear.gdshaderinc"
void vertex(){
#ifdef JOIN_INLAY
	join_pos=VERTEX;
	join_face=NORMAL;
#endif
	timber_position = VERTEX;
	timber_face = NORMAL;
	timber_batch = fract(dot(floor(MODEL_MATRIX[3].xyz*2.0+0.5), vec3(.317,.173,.559)));
}

void fragment(){
	if (see_cut(VERTEX, VIEW_MATRIX, PROJECTION_MATRIX, CAMERA_POSITION_WORLD, FRAGCOORD.xy)) discard;
	vec2 uv = UV;
	if(projected){
		vec3 n = abs(timber_face);
		vec3 p = timber_position;
		uv = n.y > .7 ? p.xz : (n.x > .7 ? p.zy : p.xy);
		uv *= vec2(2.5,1.);
	}
	ALBEDO = texture(paint,uv).rgb * stain;
	ROUGHNESS = .8;
	SPECULAR = .2;
	dress_wood(timber_position,timber_face,timber_batch,uv,VERTEX,kind,variant,ALBEDO,NORMAL,ROUGHNESS,SPECULAR);
#ifdef JOIN_INLAY
	inlay(ALBEDO,METALLIC,ROUGHNESS);
#endif
	hand_wear(timber_position,timber_face,VERTEX,1,.85,ALBEDO,ROUGHNESS,NORMAL);
}
