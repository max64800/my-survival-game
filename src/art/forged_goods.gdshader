shader_type spatial;
render_mode cull_disabled,diffuse_burley,specular_schlick_ggx;
#include "res://src/art/see_through.gdshaderinc"
uniform sampler2D stone:source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D timber:source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D earth:source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D fibre:source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform int work=0;
uniform bool equipment=false;
// X is string release and Y is the bolt's seating progress.
uniform vec2 bow_state=vec2(0.,1.);
varying vec3 pos;
varying vec3 axis;
varying flat int finish;
#include "res://src/art/hand_wear.gdshaderinc"
void vertex(){
	if(equipment && UV.y>0.){
		if(UV.y>1.5){
			if(bow_state.y<=0.) VERTEX=vec3(0.);
			else VERTEX+=vec3(0.,.058,.045)*(1.-bow_state.y);
		}else VERTEX.y+=.144*bow_state.x*UV.y;
	}
	pos=VERTEX;
	axis=NORMAL;
	finish=int(UV.x+.5);
	if(finish==9){
		float fall=fract(TIME*1.2);
		VERTEX.y-=.33*fall*fall;
	}
	if(finish==7){
		float loose=smoothstep(.045,.275,VERTEX.x);
		VERTEX.z+=loose*(.056*sin(TIME*2.8-13.*VERTEX.x)+.012*sin(TIME*5.+VERTEX.y*20.));
		VERTEX.y+=loose*.017*cos(TIME*2.31-14.*VERTEX.x);
	}
}
void fragment(){
	if(see_cut(VERTEX,VIEW_MATRIX,PROJECTION_MATRIX,CAMERA_POSITION_WORLD,FRAGCOORD.xy)) discard;
	if(!FRONT_FACING) NORMAL=-NORMAL;
	vec3 n=abs(axis);
	vec2 uv=n.y>max(n.x,n.z)?pos.xz:(n.x>n.z?pos.zy:pos.xy);
	if(equipment) uv*=3.65;
	float shade=.84+.16*axis.y+.08*smoothstep(.0,.35,pos.y);
	vec3 c=COLOR.rgb;
	float texture_value=texture(stone,uv*1.94).g;
	float wear=1.-max(max(n.x,n.y),n.z);
	float d=texture_value;
	SPECULAR=.24;
	ROUGHNESS=.86;
	if(finish==0){
		float chip=texture(stone,uv*4.23+vec2(.13,.37)).r;
		c*=.31+1.72*d+.46*chip;
		c*=.95+.098*sin(pos.y*40.+6.*d+pos.x*7.);
		d+=.38*chip;
		c+=vec3(.037,.029,.022)*smoothstep(.09,.31,wear)*smoothstep(.08,.39,d);
	}else if(finish==1){
		c*=.51+1.73*d;
		c+=vec3(.084,.079,.068)*smoothstep(.12,.29,wear);
		ROUGHNESS=.46+.19*d;
		METALLIC=.5;
		SPECULAR=.41;
	}else if(finish==2 || finish==8){
		d=texture(timber,uv*vec2(2.2,1.08)).r;
		float ring=sin(74.*uv.x+4.*d+1.8*sin(11.*uv.y));
		c*=.48+1.24*d+.09*ring;
		if(finish==8)c*=.79+.25*sin(119.*uv.x+5.*d);
	}else if(finish==3 || finish==7){
		d=texture(fibre,uv*2.65).r;
		c*=.54+1.29*d;
	}else if(finish==4){
		EMISSION=c*(.31+texture_value*.47);
		if(c.r>.67 && c.g<.27) EMISSION*=1.17+.19*sin(TIME*5.+pos.x*17.+pos.z*33.);
		ROUGHNESS=.41;
	}else if(finish==5 || finish==9){
		ROUGHNESS=.24;
		c+=vec3(.018,.036,.042)*(.5+.5*sin(41.*length(pos.xz)-TIME*2.));
	}else{
		d=texture(earth,uv*2.29).r;
		c*=.61+2.51*d;
	}
	if(work>0){
		float grit=texture(earth,uv*1.78).r;
		float chips=texture(stone,uv*6.8+vec2(.18,.46)).g;
		vec2 slash=mat2(vec2(.86,.51),vec2(-.51,.86))*uv;
		float scrape=textureGrad(stone,slash*vec2(2.9,54.),dFdx(slash)*vec2(2.9,54.),dFdy(slash)*vec2(2.9,54.)).r;
		float nick=smoothstep(.17,.36,scrape)*smoothstep(.12,.36,chips);
		vec2 cell=floor(slash*vec2(6.,11.));
		vec2 local=fract(slash*vec2(6.,11.))-.5;
		float seed=fract(sin(dot(cell,vec2(74.,133.)))*4387.);
		float cut=local.y+(seed-.5)*local.x+.04*sin(local.x*6.);
		float line=(1.-smoothstep(.007,.04+fwidth(slash.y)*6.,abs(cut)))*(1.-smoothstep(.08,.46,abs(local.x)));
		line*=smoothstep(.52,.93,seed);
		if(finish<4) c*=1.-.8*line;
		if(finish==0 || finish==1){
			c*=clamp(.49+grit*1.38+chips*.96,.48,1.34);
			c+=vec3(.24,.195,.144)*nick;
			d-=line*.6;
			d+=.6*grit+.32*chips-.38*nick;
			ROUGHNESS+=.09-.28*nick;
			if(work==1 || work==2){
				float x=work==2?abs(pos.x)-.712:pos.x;
				float soot=length(vec2(x*1.39,(pos.y-.48)*.77));
				float smoke=1.-smoothstep(.17,.55,soot+.33*(grit-chips));
				float base=1.-smoothstep(.04,.28,pos.y+grit*.29-.08);
				float ash=max(base,max(smoke*smoothstep(.08,.29,pos.z),smoothstep(1.11,1.46,pos.y)));
				c*=1.-min(.91,ash*(.78+.75*chips));
			}
			if(work==7 && finish==1 && c.r>c.b*1.7){
				c=mix(c,vec3(.024,.131,.115),smoothstep(.41,.69,grit+chips*.67)*.86);
			}
		}else if(finish==2 || finish==8 || finish==3){
			c*=.72+.84*chips+.31*grit;
			if(work==6 && axis.y>.96 && pos.y<.59){
				float grain=length(pos.xz+vec2(.057,.014))+.024*chips+.011*d;
				c*=.89+.13*sin(222.*grain);
			}
		}else if(finish==5 && work==7){
			float ripple=length(pos.xz);
			float wave=ripple-.31*fract(TIME*1.2);
			float ring=cos(93.*wave)*exp(-abs(wave)*26.);
			c*=.61+.94*chips;
			d+=.24*chips;
			c+=vec3(.074,.124,.123)*pow(max(0.,ring),5.)*(1.-smoothstep(.0,.37,ripple));
			d+=.086*ring;
		}
	}
	vec3 a=dFdx(VERTEX),b=dFdy(VERTEX);
	vec3 t=cross(b,NORMAL),s=cross(NORMAL,a);
	float det=dot(a,t);
	vec3 grad=sign(det)*(t*dFdx(d)+s*dFdy(d))/max(.0000001,abs(det));
	NORMAL=normalize(NORMAL-grad*(finish==6?.009:.0054)/(1.+.047*length(grad)));
	ALBEDO=c*shade;
	hand_wear(equipment?pos*2.72:pos,axis,VERTEX,finish==0?4:(finish==1?2:(finish==3?5:((finish==2 || finish==8)?1:0))),equipment?1.22:(work==0?.9:0.),ALBEDO,ROUGHNESS,NORMAL);
}
