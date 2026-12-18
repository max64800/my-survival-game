shader_type spatial;
render_mode cull_disabled;
// F807: the stand-in paint for a built piece's own model (a plain StandardMaterial3D from its .glb) while it sits
// between the camera and the dwarf. Same colour, picture, roughness and shine, plus the see-through circle.
// Made by CameraFade (src/player/camera_fade.gd); don't set it up by hand. ("cull_disabled" is swapped to
// "cull_back" in code for one-sided models.)
#include "res://src/art/see_through.gdshaderinc"

uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_tex = false;
uniform bool use_color = false;
uniform vec3 uv_scale = vec3(1.0);
uniform vec3 uv_offset = vec3(0.0);
uniform int wear_kind=0;
uniform float roughness = 1.0;
uniform float metallic = 0.0;
uniform float specular = 0.5;
uniform vec3 emission : source_color = vec3(0.0);
uniform float emission_energy = 0.0;
// F766 (Nov 23): dungeon floors share one paint for every tile, so "floors below his chest stay solid" is done here:
// a floor's dots lower than his chest are never left out.
#include "res://src/art/ember_stone.gdshaderinc"
uniform bool keep_low = false;

#include "res://src/art/hewn_stone.gdshaderinc"

#ifdef RUIN_FINISH
#include "res://src/art/ruin_finish.gdshaderinc"
uniform vec3 patina;
#endif

#ifdef WORKSHOP
#include "res://src/art/workshop.gdshaderinc"
uniform vec3 craft;
#endif

#ifdef JOIN_INLAY
#include "res://src/art/workshop_inlay.gdshaderinc"
#endif
#include "res://src/art/hand_wear.gdshaderinc"
varying vec3 wear_pos;
varying vec3 wear_axis;
void vertex() {
	wear_axis=NORMAL;
	wear_pos=VERTEX;
#ifdef JOIN_INLAY
	join_pos=VERTEX;
	join_face=NORMAL;
#endif
#ifdef WORKSHOP
	shop_pos=VERTEX;
	shop_axis=NORMAL;
#endif
#ifdef RUIN_FINISH
	ruin_local=VERTEX;
	ruin_face=NORMAL;
	ruin_shift=fract(dot(floor(MODEL_MATRIX[3].xyz*2.+.5),vec3(.239,.411,.193)));
#endif
	hewn_local = VERTEX;
	hewn_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	UV = UV * uv_scale.xy + uv_offset.xy;
}

void fragment() {
	bool low = keep_low && (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).y < see_target.y;
	if (!low && see_cut(VERTEX, VIEW_MATRIX, PROJECTION_MATRIX, CAMERA_POSITION_WORLD, FRAGCOORD.xy)) {
		discard;
	}
	vec4 c = albedo;
	if (has_tex) {
		c *= texture(albedo_tex, UV);
	}
	if (use_color) {
		c *= COLOR;
	}
	ALBEDO = c.rgb;
	float copper = 0.0;
	if (hewn > 0.0) {
		ALBEDO = hewn_color(c.rgb, mat3(INV_VIEW_MATRIX) * NORMAL, copper);
	}
	ROUGHNESS = roughness;
	weather_keep(VERTEX, INV_VIEW_MATRIX, ALBEDO, NORMAL, ROUGHNESS);
	METALLIC = metallic;
	ROUGHNESS = mix(ROUGHNESS,.41,copper);
	METALLIC = mix(METALLIC,.54,copper);
	SPECULAR = specular;
#ifdef RUIN_FINISH
	weather_ruin(patina,VERTEX,UV,ALBEDO,NORMAL,ROUGHNESS,SPECULAR,METALLIC);
#endif
	EMISSION = emission * emission_energy;
#ifdef WORKSHOP
	hand_finish(craft,VERTEX,UV,ALBEDO,NORMAL,ROUGHNESS,SPECULAR,METALLIC,EMISSION);
#endif
#ifdef JOIN_INLAY
	inlay(ALBEDO,METALLIC,ROUGHNESS);
#endif
	hand_wear(wear_pos,wear_axis,VERTEX,wear_kind,1.,ALBEDO,ROUGHNESS,NORMAL);
}
