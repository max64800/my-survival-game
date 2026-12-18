shader_type spatial;
render_mode diffuse_burley;
uniform sampler2D bark : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D moss : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 repeats;
void fragment() {
	vec2 uv = UV * repeats;
	vec3 wood = texture(bark, uv).rgb;
	vec3 lichen = texture(moss, uv*1.32).rgb;
	float patch = smoothstep(.23,.72,COLOR.a+lichen.g*.5);
	float exposed = smoothstep(.38,.94,COLOR.r);
	vec3 ridge = wood * mix(vec3(.46,.42,.37),vec3(1.53,1.23,.91),exposed);
	ridge += vec3(.09,.045,.012)*exposed*exposed;
	ALBEDO = mix(ridge,lichen*vec3(.93,1.47,.68),patch);
	ROUGHNESS = mix(.87,.56,exposed*(1.-patch));
}
