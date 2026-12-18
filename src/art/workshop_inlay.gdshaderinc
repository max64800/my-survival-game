// Narrow metal bindings follow each piece through rotations and LOD changes.
varying vec3 join_pos;
varying vec3 join_face;
uniform int join_kind;

void inlay(inout vec3 c,inout float metal,inout float rough){
	vec3 p=join_pos;
	float d=0.;
	float width=.034;
	if(join_kind==1){
		d=abs(p.y-.125);
	}else if(join_kind==2){
		d=abs(p.y-.217);
		width=.025;
	}else if(join_kind==3){
		d=abs(abs(p.y-.5)-.412);
		width=.051;
	}else if(join_kind==4){
		d=abs(p.y-.152);
		width=.031;
	}else if(join_kind==5){
		d=abs(abs(p.x)-.883);
	}else if(join_kind==6){
		d=abs(abs(p.x)-.793);
		width=.052;
	}else if(join_kind==7){
		d=abs(length(p.xz)-1.47);
		width=.049;
	}else{
		d=abs(p.y-.71);
	}
	float aa=max(.001,fwidth(d)*.64);
	float band=1.-smoothstep(width-aa,width+aa,d);
	float rim=smoothstep(.57,.82,d/width);
	float light=.78+.33*abs(join_face.y)+.18*join_face.y;
	vec3 forge=mix(vec3(.052,.042,.042),vec3(.428,.187,.051),rim);
	c=mix(c,forge*(.71+dot(c,vec3(.77,.88,.31)))*light,band);
	metal=mix(metal,.58,band);
	rough=mix(rough,.44,band);
}
