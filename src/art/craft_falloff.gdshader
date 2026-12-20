shader_type canvas_item;
void fragment(){
	vec2 p = UV*2.-1.;
	float corners = dot(p,p);
	vec4 view = texture(TEXTURE,UV);
	view.rgb *= 1.-smoothstep(.39,1.95,corners)*.38;
	COLOR = view;
}
