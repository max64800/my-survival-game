shader_type spatial;
uniform sampler2D rock:source_color,repeat_enable,filter_linear_mipmap_anisotropic;
varying vec2 floor_position;
void vertex(){
	floor_position=VERTEX.xz-vec2(0.,4.);
}
void fragment(){
	vec2 p=floor_position;
	vec2 cell=p*vec2(.66,1.);
	cell.x+=mod(floor(cell.y),2.)*.5;
	float v=texture(rock,p*.34).r;
	vec2 cut=abs(fract(cell)-.5);
	float grout=smoothstep(.476,.50,max(cut.x,cut.y)+v*.022);
	float r=length(p);
	float angle=atan(p.y,p.x);
	float border=min(abs(r-6.55),abs(r-6.84));
	float mark=1.-smoothstep(.016,.042,border);
	float chevron=abs(r-6.22-.18*abs(sin(angle*16.)));
	mark+=1.-smoothstep(.018,.035,chevron);
	float stain=.84+.16*sin(dot(floor(cell),vec2(2.13,4.71)));
	ALBEDO=mix(vec3(.095,.116,.145)*stain,vec3(.36,.189,.067),mark)
		*(.45+1.25*v)*(1.-grout*.64);
	ROUGHNESS=.91-.32*mark;
	METALLIC=.42*mark;
}
