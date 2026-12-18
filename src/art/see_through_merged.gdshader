shader_type spatial;
render_mode cull_disabled;
// F1320 (Dec 12): one paint for a model's many picture sheets. A brick wall wore 14-24 paints (one per brick colour,
// mortar, lime, moss: the variant-sheet texture rule), and the graphics card draws every paint of every batch on its
// own: Orrin made 7,400 draw calls. MergedLook joins a model's plain paints into one part; each corner carries its
// paint's number in UV2.x, and this shader looks up that paint's colour, picture, roughness and shine.
// Same look as see_through.gdshader (same see-through circle); made by MergedLook, don't set it up by hand.
// ("cull_disabled" is swapped to "cull_back" in code for one-sided models.)
#include "res://src/art/see_through.gdshaderinc"

uniform sampler2D tex[16] : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 albedo[16];  // linear colour
uniform vec4 uvso[16];    // xy = uv scale, zw = uv offset
uniform vec4 rmse[16];    // roughness, metallic, specular, emission energy
uniform vec4 emis[16];    // xyz = linear emission colour, w = 1 picture + 2 vertex colour
#include "res://src/art/ember_stone.gdshaderinc"
uniform bool keep_low = false;

#ifdef ROOTWOOD
#include "res://src/art/rootwood.gdshaderinc"
uniform vec2 styles[16];
#endif
#ifdef HEARTHBRICK
#include "res://src/art/hearthbrick.gdshaderinc"
uniform vec2 kiln[16];
#endif
#ifdef STONEHOLD
#include "res://src/art/stonehold.gdshaderinc"
uniform vec2 quarry[16];
#endif
varying flat int layer;

#include "res://src/art/hewn_stone.gdshaderinc"

#ifdef RUIN_FINISH
#include "res://src/art/ruin_finish.gdshaderinc"
uniform vec3 patina[16];
#endif

#ifdef WORKSHOP
#include "res://src/art/workshop.gdshaderinc"
uniform vec3 craft[16];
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
#ifdef STONEHOLD
	rock_pos = VERTEX;
	rock_face = NORMAL;
#endif
#ifdef HEARTHBRICK
	clay_pos = VERTEX;
	clay_face = NORMAL;
#endif
#ifdef ROOTWOOD
	timber_position = VERTEX;
	timber_face = NORMAL;
	timber_batch = fract(dot(floor(MODEL_MATRIX[3].xyz*2.0+0.5), vec3(.317,.173,.559)));
#endif
	hewn_local = VERTEX;
	hewn_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	layer = clamp(int(UV2.x + 0.5), 0, 15);
	vec4 s = uvso[layer];
	UV = UV * s.xy + s.zw;
}

void fragment() {
	bool low = keep_low && (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).y < see_target.y;
	if (!low && see_cut(VERTEX, VIEW_MATRIX, PROJECTION_MATRIX, CAMERA_POSITION_WORLD, FRAGCOORD.xy)) {
		discard;
	}
	// (slopes worked out before any branch: inside one they are undefined, and the far mip levels would shimmer)
	vec2 dx = dFdx(UV);
	vec2 dy = dFdy(UV);
	int l = layer;
	vec4 c = albedo[l];
	int flags = int(emis[l].w + 0.5);
	if ((flags & 1) != 0) {
		vec4 t = vec4(1.0);
		switch (l) {
			case 0: t = textureGrad(tex[0], UV, dx, dy); break;
			case 1: t = textureGrad(tex[1], UV, dx, dy); break;
			case 2: t = textureGrad(tex[2], UV, dx, dy); break;
			case 3: t = textureGrad(tex[3], UV, dx, dy); break;
			case 4: t = textureGrad(tex[4], UV, dx, dy); break;
			case 5: t = textureGrad(tex[5], UV, dx, dy); break;
			case 6: t = textureGrad(tex[6], UV, dx, dy); break;
			case 7: t = textureGrad(tex[7], UV, dx, dy); break;
			case 8: t = textureGrad(tex[8], UV, dx, dy); break;
			case 9: t = textureGrad(tex[9], UV, dx, dy); break;
			case 10: t = textureGrad(tex[10], UV, dx, dy); break;
			case 11: t = textureGrad(tex[11], UV, dx, dy); break;
			case 12: t = textureGrad(tex[12], UV, dx, dy); break;
			case 13: t = textureGrad(tex[13], UV, dx, dy); break;
			case 14: t = textureGrad(tex[14], UV, dx, dy); break;
			default: t = textureGrad(tex[15], UV, dx, dy); break;
		}
		c *= t;
	}
	if ((flags & 2) != 0) {
		c *= COLOR;
	}
	vec4 p = rmse[l];
	ALBEDO = c.rgb;
	float copper = 0.0;
	if (hewn > 0.0) {
		ALBEDO = hewn_color(c.rgb, mat3(INV_VIEW_MATRIX) * NORMAL, copper);
	}
	ROUGHNESS = p.x;
	weather_keep(VERTEX, INV_VIEW_MATRIX, ALBEDO, NORMAL, ROUGHNESS);
	METALLIC = p.y;
	ROUGHNESS = mix(ROUGHNESS,.41,copper);
	METALLIC = mix(METALLIC,.54,copper);
	SPECULAR = p.z;
#ifdef ROOTWOOD
	vec2 style = styles[l];
	if (style.x >= 0.) {
		dress_wood(timber_position,timber_face,timber_batch,UV,VERTEX,int(style.x),style.y,ALBEDO,NORMAL,ROUGHNESS,SPECULAR);
	}
#endif
#ifdef HEARTHBRICK
	fire_clay(kiln[l], VERTEX, ALBEDO, NORMAL, ROUGHNESS, SPECULAR);
#endif
#ifdef STONEHOLD
	hew(quarry[l], VERTEX, ALBEDO, NORMAL, ROUGHNESS, SPECULAR);
#endif
#ifdef RUIN_FINISH
	weather_ruin(patina[l],VERTEX,UV,ALBEDO,NORMAL,ROUGHNESS,SPECULAR,METALLIC);
#endif
	EMISSION = emis[l].xyz * p.w;
#ifdef WORKSHOP
	hand_finish(craft[l],VERTEX,UV,ALBEDO,NORMAL,ROUGHNESS,SPECULAR,METALLIC,EMISSION);
#endif
#ifdef JOIN_INLAY
	inlay(ALBEDO,METALLIC,ROUGHNESS);
#endif
	hand_wear(wear_pos,wear_axis,VERTEX,flags >> 2,1.,ALBEDO,ROUGHNESS,NORMAL);
}
