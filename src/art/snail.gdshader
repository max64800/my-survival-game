shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D paint : source_color,filter_linear_mipmap;
uniform sampler2D slate : source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D lichen : source_color,repeat_enable,filter_linear_mipmap;
uniform int part;
instance uniform vec3 shell_tint = vec3(1.);
uniform vec3 stone;
uniform vec3 herb;
varying vec3 local;
varying vec3 axis;
#include "res://src/art/hand_wear.gdshaderinc"
void vertex(){
	if(part==2){
		float folds=sin(atan(VERTEX.x,VERTEX.z)*32.+VERTEX.y*6.);
		VERTEX.xz*=1.+.012*folds;
	}
	// Keep the baked moustache vertices for gameplay's mesh-derived reach.
	if(part==3) VERTEX=vec3(0.,0.,.48);
	local=VERTEX;
	axis=NORMAL;
}
void fragment(){
	if(!FRONT_FACING) NORMAL=-NORMAL;
	vec3 base=texture(paint,UV).rgb;
	float v=dot(base,vec3(.29,.57,.14));
	vec2 q=vec2(local.z+.65*local.x,local.y-.36*local.x);
	float rock=texture(slate,q*1.95).g;
	float moss=texture(lichen,q*2.86).g;
	float lift=smoothstep(-.5,.92,axis.y);
	float ridge=sin(local.y*27.+local.z*11.+rock*5.);
	float grain=clamp(.59+1.34*rock,.63,1.34);
	vec3 c;
	ROUGHNESS=.85;
	SPECULAR=.24;
	if(part==0){
		float strata=smoothstep(.48,.83,ridge);
		c=mix(stone,base*.42,.27)*(.39+.89*sqrt(v)+.23*lift+.11*strata)*grain;
		c+=vec3(.064,.059,.049)*smoothstep(.45,.86,v)*lift;
		c=mix(c,herb*(.48+1.57*moss),.64*smoothstep(.19,.41,moss)*lift);
		c*=shell_tint;
	}else if(part==1 || part==2){
		float skirt=part==2?1.-smoothstep(.015,.11,local.y):0.;
		float bands=sin(37.*local.y+4.*sin(local.z*12.)+rock*7.);
		c=mix(vec3(.022,.024,.029),vec3(.13,.12,.078)+herb*.26,clamp(.13+v*.87+.24*lift,0.,1.));
		c*=grain*(.61+.69*v+.09*bands);
		c=mix(c,c*vec3(1.33,1.03,.76),skirt);
		if(part==2){
			float flutes=sin(atan(local.x,local.z)*32.+local.y*6.);
			c*=.69+.14*flutes+.1*bands;
		}
		ROUGHNESS=.55+.11*rock;
		SPECULAR=.34;
	}else if(part==4){
		c=herb*(.32+1.18*sqrt(v)+.49*lift)*(.46+1.6*moss);
		c+=base*.084;
	}else{
		if(part==6){
			float fibre=.5+.5*sin(42.*UV.y+3.*sin(UV.x*5.)+rock*3.);
			c=herb*(.24+.75*COLOR.r+.42*lift)*(.51+1.23*moss+.16*fibre);
			c=mix(c,vec3(.31,.25,.105),.19*smoothstep(.53,.82,COLOR.g)*lift);
			ROUGHNESS=.76;
		}else{
			c=COLOR.rgb*mix(vec3(1.),stone*8.,.48)*grain;
		}
	}
	float detail=part==4 || part==6 ? moss:rock;
	vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX);
	vec3 a=cross(dy,NORMAL),b=cross(NORMAL,dx);
	float det=dot(dx,a);
	vec3 grad=sign(det)*(a*dFdx(detail)+b*dFdy(detail))/max(.0000001,abs(det));
	NORMAL=normalize(NORMAL-grad*.009/(1.+.061*length(grad)));
	ALBEDO=c;
	hand_wear(local,axis,VERTEX,part==0?4:(part==4?8:0),.72,ALBEDO,ROUGHNESS,NORMAL);
}
