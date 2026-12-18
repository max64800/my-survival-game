shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D paint : source_color, filter_linear_mipmap_anisotropic;
uniform int part;
uniform int brood;
varying vec3 point;
#include "res://src/art/hand_wear.gdshaderinc"
varying vec3 wear_axis;
void vertex(){
	wear_axis=NORMAL;
	// Narrow the broad inner and outer ears together, sweeping the tips back.
	if(part==1 || part==2){
		float h=smoothstep(.73,.96,VERTEX.y);
		float spread=brood==0?.39:(brood==1?.26:(brood==2?.08:.52));
		VERTEX.x*=1.0+spread*h;
		VERTEX.z-=.102*h;
		VERTEX.y+=(brood==0?-.021:(brood==1?.036:(brood==2?.092:-.053)))*h;
	}
	if(part==6 && VERTEX.z>.24 && abs(VERTEX.x)<.05){
		VERTEX.y-=.021*(1.0-smoothstep(.602,.64,VERTEX.y));
	}
	point=VERTEX;
}
void fragment(){
	if(!FRONT_FACING){NORMAL=-NORMAL;}
	vec3 c=texture(paint,UV).rgb;
	float v=dot(c,vec3(.48,.4,.12));
	vec3 ink=vec3(.021,.019,.027);
	vec3 red=vec3(.25,.068,.026);
	vec3 col=mix(ink,red,smoothstep(.02,.46,v));
	float r=.86;
	if(part==0){
		float bib=smoothstep(.56,.75,point.y);
		col=mix(ink*.54,vec3(.36,.116,.039),smoothstep(.025,.62,v)*(.48+.52*bib));
		col+=c*.085;
	}else if(part==1){
		col=mix(ink,red,v*.62);
	}else if(part==2 || part==3){
		vec3 deep=vec3(.038,.009,.016);
		float wash=smoothstep(.015,.39,v);
		col=mix(deep,vec3(.24,.044,.024),wash)+c*.09;
		if(part==2){col*=.23+.35*smoothstep(.74,.94,point.y);}
		BACKLIGHT=col*.21;
		r=.73;
	}else if(part==4){
		col=mix(ink*.58,vec3(.37,.147,.058),smoothstep(.02,.47,v));
		r=.64;
	}else if(part==5){
		col=mix(ink*.3,vec3(.088,.032,.028),v);
		r=.52;
	}else if(part==6){
		col=mix(vec3(.085,.043,.03),vec3(.83,.605,.32),smoothstep(.02,.65,v));
		r=.55;
	}
	vec3 hue=brood==0?vec3(.227,.296,.067):(brood==1?vec3(.58,.074,.012):(brood==2?vec3(.175,.474,.64):vec3(.391,.068,.256)));
	if(part==2 || part==3){
		float value=smoothstep(.025,.53,v);
		float crest=smoothstep(.60,.95,point.y);
		float pattern=sin(32.0*abs(point.x)+point.z*14.+v*3.);
		float mark=smoothstep(.63,.96,pattern);
		col=mix(hue*.113,hue,.12+.85*value);
		if(part==2) col*=.43+.58*crest;
		if(part==3 && brood==1) EMISSION=vec3(.59,.058,.003)*mark*.46;
		if(part==3 && brood==2) col+=vec3(.23,.41,.47)*mark*.55;
		if(part==3 && brood==3) col+=vec3(.32,.045,.128)*mark*.6;
		BACKLIGHT=col*.26;
	}else if(part==0 || part==1 || part==4){
		col=mix(col,hue*(.05+.65*v),.60);
	}
	ALBEDO=col;
	ROUGHNESS=r;
	SPECULAR=.27;
	hand_wear(point,wear_axis,VERTEX,part==2 || part==3?5:0,.65,ALBEDO,ROUGHNESS,NORMAL);
}
