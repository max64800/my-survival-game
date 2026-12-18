shader_type spatial;
render_mode cull_disabled;
#include "res://src/art/see_through.gdshaderinc"
uniform sampler2D brush:source_color,filter_linear_mipmap,repeat_enable;
#include "res://src/art/hand_wear.gdshaderinc"
varying vec3 wear_pos;
varying vec3 wear_axis;
void vertex(){
	wear_axis=NORMAL;
	wear_pos=VERTEX;}
void fragment(){
	if(see_cut(VERTEX,VIEW_MATRIX,PROJECTION_MATRIX,CAMERA_POSITION_WORLD,FRAGCOORD.xy)) discard;
	float fleck=texture(brush,UV*vec2(.68,1.8)).g;
	ALBEDO=COLOR.rgb*(.54+1.28*fleck);
	float stock=COLOR.a;
	METALLIC=stock>.6?.51:0.;
	ROUGHNESS=stock>.6?.47:.88;
	if(stock<.2) EMISSION=COLOR.rgb*(1.3+fleck);
	hand_wear(wear_pos,wear_axis,VERTEX,stock<.2?0:(stock>.6?3:1),.82,ALBEDO,ROUGHNESS,NORMAL);
}
