// Preserve the authored paint, mottling and mortar. Use luminance changes in the
// existing mipmapped stone sheets to turn the light across the grain.
global uniform vec4 ember_keep;
void weather_keep(vec3 v, mat4 inv, inout vec3 c, inout vec3 n, inout float rough) {
	if (ember_keep.w > 0.5) {
		vec3 p = (inv * vec4(v,1.0)).xyz - ember_keep.xyz;
		float mask = (1.0-smoothstep(4.4,5.45,length(p.xz))) * smoothstep(-0.8,0.1,p.y) * (1.0-smoothstep(8.0,9.0,p.y));
		float value = dot(c,vec3(0.25,0.65,0.10));
		vec3 dx = dFdx(v);
		vec3 dy = dFdy(v);
		vec3 sx = cross(dy,n);
		vec3 sy = cross(n,dx);
		float det = dot(dx,sx);
		vec3 slope = sign(det)*(dFdx(value)*sx+dFdy(value)*sy) / max(abs(det),0.0000001);
		n = normalize(n - mask * slope * (0.047 / (1.0 + 0.14 * length(slope))));
		float seep = (1.0-smoothstep(0.1,2.15,p.y+0.25*sin(3.1*p.x+1.9*p.z))) * mask;
		c *= mix(vec3(1.0), vec3(0.59,0.68,0.56),seep);
		c *= 1.0 + mask * (smoothstep(0.035,0.26,value)-0.4)*0.33;
		rough *= 1.0 - 0.28*seep;
	}
}
