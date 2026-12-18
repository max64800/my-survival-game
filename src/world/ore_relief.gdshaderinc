// Layout in ore_relief.res: branching copper/silver, pocket copper/silver.
uniform sampler2DArray ore_relief : filter_linear_mipmap_anisotropic, repeat_enable;
uniform int ore_style : hint_range(0,2) = 1;

void vein_finish(int ore_id,vec3 op,vec3 ox,vec3 oy,vec3 weights,vec3 wall,inout vec4 paint,inout vec3 normal){
	// Continuous world-space warp. Adjacent chunks and mined faces share the same seams.
	if (ore_style==1) {
		vec3 phase=op.yzx*3.17+op.zxy*1.41+op*1.92;
		vec3 slope=.112*cos(phase);
		op+=.112*sin(phase);
		ox+=slope*(ox.yzx*3.17+ox.zxy*1.41+ox*1.92);
		oy+=slope*(oy.yzx*3.17+oy.zxy*1.41+oy*1.92);
	}
	bool argent=ore_id==9;
	float layer=float((ore_style-1)*2+(argent?1:0));
	vec4 x=textureGrad(ore_relief,vec3(op.zy,layer),ox.zy,oy.zy);
	vec4 y=textureGrad(ore_relief,vec3(op.xz,layer),ox.xz,oy.xz);
	vec4 z=textureGrad(ore_relief,vec3(op.xy,layer),ox.xy,oy.xy);
	vec3 blend=weights*weights;
	blend/=dot(blend,vec3(1.));
	vec4 sample_ore=x*blend.x+y*blend.y+z*blend.z;
	float exposed=smoothstep(.12,.77,sample_ore.b);
	float tone=sample_ore.a;
	vec3 strata=mix(paint.rgb,vec3(dot(paint.rgb,vec3(.29,.6,.11))),.48);
	vec3 rock=strata*(argent?vec3(.59,.68,.82):vec3(.69,.64,.58))*(.32+tone*1.44);
	float seam=1.-smoothstep(.10,.35,tone);
	vec3 border=argent?vec3(.105,.158,.187):vec3(.012,.137,.108);
	rock=mix(rock,border,.46*seam);
	vec3 low=argent?vec3(.076,.126,.18):vec3(.19,.029,.012);
	vec3 high=argent?vec3(.94,.97,1.):vec3(.93,.315,.087);
	vec3 native=mix(low,high,smoothstep(.23,1.,tone));
	native*=.82+.41*paint.r;
	paint=vec4(mix(rock,native,exposed),exposed*(.38+.62*tone));
	vec3 slope=vec3(0.,x.g-.5,x.r-.5)*blend.x+vec3(y.r-.5,0.,y.g-.5)*blend.y+vec3(z.r-.5,z.g-.5,0.)*blend.z;
	slope-=wall*dot(slope,wall);
	normal=normalize(mix(normal,wall,exposed*.72)+slope*2.06);
}
