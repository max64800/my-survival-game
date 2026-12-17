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

varying flat int layer;

void vertex() {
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
	ROUGHNESS = p.x;
	weather_keep(VERTEX, INV_VIEW_MATRIX, ALBEDO, NORMAL, ROUGHNESS);
	METALLIC = p.y;
	SPECULAR = p.z;
	EMISSION = emis[l].xyz * p.w;
}
