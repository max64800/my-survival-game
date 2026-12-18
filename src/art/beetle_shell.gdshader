shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D paint : source_color,filter_linear_mipmap;
uniform sampler2D slate : source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D lichen : source_color,repeat_enable,filter_linear_mipmap;
uniform int part;
uniform vec3 tone;
uniform vec3 tint;
uniform float growth;
varying vec3 p;
varying vec3 face;

#include "res://src/art/hand_wear.gdshaderinc"
void vertex(){
	// Give the hooked pincers a heavier cross-section without changing reach.
	if(part==3){
		float t=smoothstep(.0,.238,VERTEX.z);
		VERTEX.x+=VERTEX.x*.31*t;
		VERTEX.y=VERTEX.y*(1.14+.47*sin(t*3.14159))-.037*t*t;
		NORMAL=normalize(vec3(NORMAL.x,NORMAL.y*.76,NORMAL.z-.14*t*NORMAL.y));
	}
	p=VERTEX;
	face=NORMAL;
}

void fragment(){
	if (!FRONT_FACING) NORMAL=-NORMAL;
	vec3 baked=texture(paint,UV).rgb;
	float value=dot(baked,vec3(.28,.58,.14));
	vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX);
	float closeup=1.-smoothstep(.003,.018,max(length(dx),length(dy)));
	vec2 uv=vec2(p.x+.57*p.z,p.y-.73*p.z)*1.82;
	vec3 rock=texture(slate,uv).rgb;
	float fleck=dot(rock,vec3(.25,.63,.12));
	float plane=sin(10.*p.x+6.*p.y-8.*p.z+fleck*2.);
	float light=smoothstep(-.65,.82,face.y);
	float relief=fleck;
	vec3 c;
	ROUGHNESS=.83;
	SPECULAR=.23;
	if(part==0 || part==4){
		// Larger slate planes pick up cool shadows and dusty sandstone edges.
		float grain=clamp(.59+1.48*fleck,.65,1.29);
		float strata=smoothstep(.2,.92,plane+.24*light);
		vec3 mineral=mix(tone,vec3(.114,.079,.054),.22*strata);
		float edge=0.;
		if(part==4){
			c=mineral*COLOR.rgb*(.49+2.35*value);
			relief+=.57*value;
			edge=COLOR.a*.85;
		}else{
			float ao=smoothstep(.018,.41,value);
			c=mineral*(.19+1.18*ao)*tint;
			edge=smoothstep(.41,.75,value)*.62;
			relief+=.34*value;
		}
		c*=grain*(.68+.47*light);
		c+=vec3(.152,.127,.093)*edge;
		// Short seams with a pale chipped lip. Both masks stay fixed to the shell.
		float bed=dot(p,vec3(1.7,3.4,-2.3))+.27*fleck+.038*abs(plane);
		float seam=fract(bed)-.5;
		float broken=smoothstep(.035,.21,fleck)*smoothstep(-.63,.10,plane)*closeup;
		float cut=(1.-smoothstep(.005,.024,abs(seam)))*broken;
		float lip=(1.-smoothstep(.0,.016,abs(seam-.026)))*broken;
		c=c*(1.-.72*cut)+vec3(.164,.137,.092)*lip;
		relief+=.12*lip-.16*cut;
		float green=smoothstep(.001,.024,baked.g-max(baked.r,baked.b));
		vec3 leaf=texture(lichen,uv*.82).rgb;
		float damp=smoothstep(.16,.42,p.y)*smoothstep(.04,.43,.62-p.z);
		float island=smoothstep(.26,.51,leaf.g+plane*.115+.163*light);
		float moss=clamp((green+.69*island*damp)*growth,0.,1.);
		c=mix(c,vec3(.013,.025,.009)+vec3(.175,.224,.051)*leaf.g*1.58,moss);
		relief+=moss*.15;
		float stripe=sin(18.*p.z+abs(p.x)*7.+3.*fleck);
		float band=smoothstep(.53,.91,stripe)*light;
		if(tone.b>.3) c+=vec3(.17,.32,.41)*band;
		else if(tone.b>.14) c+=vec3(.24,.044,.134)*band;
		else if(tone.g<.04){
			float hot=smoothstep(.90,.99,stripe)*light;
			c+=vec3(.45,.055,.006)*hot;
			EMISSION=vec3(.61,.078,.002)*hot;
		}else c+=vec3(.068,.094,.012)*band;
		ROUGHNESS=.82-.19*edge;
		// Low side light catches the chipped planes even in the dark passage.
		vec3 flat_normal=normalize(cross(dx,dy));
		flat_normal*=sign(dot(flat_normal,NORMAL));
		NORMAL=normalize(mix(NORMAL,flat_normal,part==0?.43:.15));
		float rim=1.-max(0.,dot(NORMAL,VIEW));
		c+=vec3(.041,.051,.058)*rim*rim*light;
	}else if(part==1){
		// Burnished brown chitin. Keep the plate seams painted on the rig.
		float crest=smoothstep(.01,.32,value);
		c=mix(vec3(.016,.009,.009),vec3(.087,.043,.025),crest)*(.62+.44*light);
		c+=vec3(.035,.019,.009)*smoothstep(.32,.5,value);
		c*=.77+.85*fleck;
		ROUGHNESS=.53;
		relief=value*.34+fleck*.28;
	}else{
		// Smoky horn at the root, ochre ivory toward the cutting edges.
		float ivory=smoothstep(.032,.62,value);
		if(part==3) ivory=mix(ivory,smoothstep(.018,.242,p.z),.72);
		c=mix(vec3(.041,.022,.015),vec3(.369,.236,.109),ivory)*(.74+fleck);
		ROUGHNESS=.58;
		relief=value*.28+fleck*.3;
	}
	vec3 a=cross(dy,NORMAL), b=cross(NORMAL,dx);
	float det=dot(dx,a);
	vec3 slope=sign(det)*(a*dFdx(relief)+b*dFdy(relief))/max(abs(det),.00000001);
	NORMAL=normalize(NORMAL-slope*min(.0047,.29/max(.001,length(slope)))*closeup);
	ALBEDO=c;
	hand_wear(p,face,VERTEX,part==0?4:(part==4?8:0),.74,ALBEDO,ROUGHNESS,NORMAL);
}
