shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
uniform float offset;
void fragment() {
	float y = 1. - UV.y;
	float time = TIME * 1.75 + offset;
	float rise = y*7. - time;
	float drift = sin(rise*.82 + offset)*.08 + sin(rise*1.7)*.034;
	float x = (UV.x - .5 - drift * (.4+y)) / (.1+.25*y);
	float density = exp(-x*x*2.5)*sin(y*3.14159);
	density *= .55 + .45*sin(rise*1.64 + sin(4.*x + time)*.45);
	ALBEDO = vec3(1.,.84,.64);
	ALPHA = .105*density;
}
