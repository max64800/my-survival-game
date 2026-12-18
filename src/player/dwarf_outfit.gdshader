// CUSTOM0 keeps the V3 bind position and edge wear independent of the animated pose.
shader_type spatial;
render_mode cull_disabled, diffuse_burley;
global uniform vec4 ember_keep;
uniform sampler2D paint : source_color, hint_default_white, filter_linear_mipmap_anisotropic;
uniform vec3 dye : source_color;
uniform vec3 base : source_color = vec3(1.0);
uniform int piece;
uniform bool bronze;
uniform float metal;
uniform float rough = 0.93;
uniform mat4 left_strap;
uniform mat4 right_strap;
varying vec4 rest;
varying vec3 strap;
#include "res://src/art/opening_region.gdshaderinc"
varying float in_cavern;
#include "res://src/art/hand_wear.gdshaderinc"
void vertex(){
	in_cavern=cavern_weight(MODEL_MATRIX[3].xyz);
	rest=CUSTOM0;
	if(piece==2){
		vec4 p=vec4(VERTEX,1.);
		strap=rest.x>0. ? (left_strap*p).xyz : (right_strap*p).xyz;
	}
}

vec3 hide_top(vec3 p,float grain,float stain) {
	float line=abs(abs(p.x)+.15*p.z-.285);
	float edge=1.-smoothstep(.001,.0026,abs(line-.020));
	float stitch=edge*smoothstep(-.25,.25,sin(53.*atan(p.z+.042,p.y-.746)));
	float stud=1.-smoothstep(.007,.009,length(vec2(line,p.y-.806)));
	float nap=.69+.46*grain+.21*stain+.06*sin(rest.z*118.+sin(rest.y*97.));
	return mix(dye,vec3(.083,.028,.011),1.-smoothstep(.024,.027,line))*nap
		+vec3(.51,.265,.075)*(.83*stitch+stud)*(.76+.35*grain);
}

vec3 mail(vec2 link) {
	link.x+=.5*mod(floor(link.y),2.);
	vec2 d=fract(link)-.5;
	float ring=1.-smoothstep(.055,.14,abs(length(d)-.35));
	return vec3(.023,.019,.016)+ring*(.55+d.y)*vec3(.18,.15,.107);
}

void fragment(){
	vec3 q=rest.xyz;
	float ax=abs(q.x);
	float grain=fract(sin(dot(floor(q*580.),vec3(13.7,72.1,41.5)))*4375.);
	float stain=.5+.25*sin(q.x*73.+sin(q.z*57.))*cos(q.y*58.)+.25*sin(dot(q,vec3(21.,34.,28.)));
	vec3 c=texture(paint,UV).rgb*base;
	float tone=max(.020,dot(c,vec3(.31,.53,.16)));
	vec3 russet=vec3(.157,.048,.019)*(.56+.38*stain+.26*grain+.8*tone);
	vec3 brass=vec3(.68,.36,.105)*(.62+.32*grain+.22*stain);
	vec3 dark=vec3(.026,.012,.009)*(.8+tone*2.);
	ROUGHNESS=rough;
	METALLIC=metal;
	if(piece==1){
		// Tunic pattern follows the shirt's original cut.
		float crease=cos(99.*q.y+12.*q.x+1.6*sin(15.*q.x));
		c=texture(paint,vec2(.5+q.x,1.-q.y)).rgb*(1.02+.16*grain+.1*crease);
	} else if(piece==2){
		float v=q.y-.625-.43*min(ax,.29);
		float field=max(v,.441-q.y-.085*ax);
		c=mix(russet,dye*(.75+.46*grain),smoothstep(-.003,.003,field));
		float track=field-.022;
		float zig=.010*(4.*abs(fract((ax+.38*abs(q.z))*18.)-.5)-1.);
		float line=min(abs(abs(track)-.016),abs(track-zig));
		c=mix(c,dark,1.-smoothstep(.018,.022,abs(track)));
		c=mix(c,brass,1.-smoothstep(.001,.003,line));
		float belt=abs(q.y-.482);
		c=mix(c,dark,1.-smoothstep(.038,.044,belt));
		c+=brass*(1.-smoothstep(.001,.003,abs(belt-.031)))*step(.0,cos(310.*(q.x+q.z)));
		float sleeve=ax+.26*(.80-q.y);
		c=mix(c,russet,smoothstep(.367,.374,sleeve));
		c=mix(c,brass,1.-smoothstep(.001,.003,abs(abs(sleeve-.393)-.015)));
		c=mix(c,hide_top(strap,grain,stain),smoothstep(.035,.060,v)*(1.-smoothstep(.345,.375,sleeve)));
	} else if(piece==3){
		float h=q.y-1.153+.30*ax;
		c=mix(russet,dye*(.8+.3*grain),smoothstep(-.004,.002,h));
		c=mix(c,dark,1.-smoothstep(.012,.016,abs(h)));
		float knot=min(abs(abs(h)-.009),abs(h-.007*(4.*abs(fract((ax+q.z*.37)*23.)-.5)-1.)));
		c=mix(c,brass,1.-smoothstep(.0008,.002,knot));
		if(h>.01){
			c=mix(c,dark,1.-smoothstep(.021,.026,ax));
			c+=brass*(1.-smoothstep(.001,.0025,abs(ax-.024)));
		}
	} else if(piece==4){
		float toe=q.z-.115+.26*(q.y-.06);
		c=mix(russet,dye,smoothstep(.107,.125,q.y));
		c=mix(c,dark,max(smoothstep(-.004,.004,toe),1.-smoothstep(.018,.029,q.y)));
		c+=brass*(1.-smoothstep(.001,.003,abs(toe+.01)))*step(.0,cos(q.x*390.));
	} else if(piece==5 || (piece==6 && q.y<.39)){
		float leg=ax-.146;
		float knee=(1.-smoothstep(.063,.071,abs(leg)))*smoothstep(.028,.085,q.z)*(1.-smoothstep(.068,.075,abs(q.y-.27)));
		c=mix(vec3(.031,.019,.016),dye*.78,knee)*(.75+.32*grain+.08*cos(84.*q.y+leg*28.));
		float seam=abs(q.y-.273+.014*cos(leg*28.));
		c+=brass*.5*(1.-smoothstep(.001,.003,abs(seam-.009)))*step(.06,sin(q.x*398.));
		c+=brass*.44*step(.1,sin(q.y*344.))*(1.-smoothstep(.001,.003,abs(abs(leg)-.062)));
	} else if(piece==6 || piece==7){
		c*=vec3(.95,.86,.80)*(.965+.09*grain-.13*step(.964,grain));
		if(ax>.48 && q.y>.65){
			float a=atan(q.y-.775,q.z+.037);
			float band=ax-.556;
			float zig=abs(fract(a*1.27324)-.5);
			float ink=min(abs(abs(band)-.015),abs(band-.039*(zig-.25)));
			c*=mix(vec3(.4,.45,.48),vec3(1.),smoothstep(.001,.0035,ink));
		}
	} else if(piece==8 || piece==9){
		c=mail(piece==8 ? UV*vec2(41.,17.) : vec2((q.x+q.z*.64)*51.,q.y*73.));
	} else if(piece>=10){
		float pits=smoothstep(.76,.94,stain+.18*grain);
		vec3 oxide=bronze?vec3(.031,.132,.107):vec3(.067,.022,.014);
		c*=.87+.16*stain+.11*grain;
		c=mix(c,oxide,clamp((pits*.48+max(-rest.w,0.)*.55)*(1.-max(rest.w,0.)),0.,.72));
		c+=vec3(1.,.73,.42)*max(rest.w,0.)*(.06+.14*grain);
		if(piece>10){
			float along=piece==13?q.y+q.z:q.x+q.z*.7;
			float d=piece==11?q.y-1.162:piece==13?ax-.582:min(abs(q.y-.417),abs(q.y-.657-.37*ax));
			float lattice=abs(fract(along*20.)-.5)*.039-.00975;
			float cut=min(abs(abs(d)-.014),abs(d-lattice));
			if(bronze)cut=min(cut,abs(d+lattice));
			c=mix(c,oxide,.86*(1.-smoothstep(.015,.019,abs(d))));
			c=mix(c,brass,1.-smoothstep(.001,.003,cut));
		}
	}
	if(in_cavern>0.){
		float fine=1.-smoothstep(.003,.012,length(fwidth(q)));
		float grit=sin(q.x*391.+q.y*275.)*sin(q.z*316.-q.y*256.);
		float dust=(1.-smoothstep(.05,.41,q.y+.055*stain))*smoothstep(.22,.82,stain);
		vec3 worked=mix(c,vec3(.19,.095,.04),dust*.38);
		if(piece==1 || piece==2){
			float hem=abs(q.y-.52+.022*cos(q.x*18.));
			float stitches=(1.-smoothstep(.002,.005,abs(hem-.024)))*smoothstep(-.25,.2,sin((q.x+q.z)*192.));
			worked=mix(worked,brass,stitches*.86);
		}
		// Raised double chevrons on both shoulder guards. Bind coordinates
		// keep the tooling on the same leather/bronze as the arm turns.
		if(piece==2 || piece==12){
			float guard=smoothstep(.236,.283,ax)*smoothstep(.73,.8,q.y);
			float strip=q.y+.39*ax-.985;
			float point=abs(fract((q.x+q.z*.55)*10.)-.5)*.054;
			float stamp=abs(strip-point);
			float border=min(abs(strip+.014),abs(strip-.041));
			float tool=1.-smoothstep(.002,.006+min(.008,fwidth(strip)),min(stamp,border));
			vec3 ground=mix(vec3(.105,.024,.009),vec3(.034,.101,.08),float(piece==12));
			float band=1.-smoothstep(.032,.043,abs(strip-.013));
			worked=mix(worked,ground*(.68+.63*stain),guard*band*.94);
			worked=mix(worked,brass*1.18,tool*guard);
		}
		if(piece>=10){
			float score=abs(sin(q.x*53.+q.z*42.+q.y*94.+stain*2.));
			float scratch=(1.-smoothstep(.012,.12,score))*smoothstep(.50,.78,stain);
			worked+=vec3(.32,.19,.09)*scratch*fine;
			ROUGHNESS=clamp(ROUGHNESS+in_cavern*(.18*stain-.15*scratch),.21,.96);
		}
		c=mix(c,worked*(1.+.105*fine*grit),in_cavern);
	}
	// Work in the original bind coordinates. Mip the weave analytically at gameplay distance.
	float weight=ember_keep.w*(1.-smoothstep(.79,1.,length((NODE_POSITION_WORLD-ember_keep.xyz-vec3(0.,6.8,9.))/vec3(26.61,11.57,30.92))));
	if(ember_keep.w>.5){
		vec2 uvp=vec2(q.x+.67*q.z,q.y+.23*q.z);
		float closeup=1.-smoothstep(.0011,.0048,length(fwidth(uvp)));
		float ribs=sin(uvp.y*178.+sin(uvp.x*45.))*sin(uvp.x*182.+3.*uvp.y);
		float weave=sin(uvp.x*785.)*sin(uvp.y*821.)*closeup;
		float fold=.5+.5*cos(q.y*82.+sin(q.z*19.)*2.+q.x*23.);
		float mud=(1.-smoothstep(.035,.37,q.y+.066*stain))*(.48+.48*stain);
		float height=0.;
		float polish=rough;
		if(piece>=10){
			float beat=.5+.5*sin(114.*q.y+sin(45.*q.z))*cos(93.*q.x+26.*q.z);
			float worn=clamp(rest.w*.78+.14*beat,0.,1.);
			float tarnish=(1.-worn)*smoothstep(.52,.84,stain+.23*beat);
			vec3 oxide=bronze?vec3(.026,.115,.081):vec3(.085,.03,.009);
			c=mix(c,mix(c*(.87+.23*beat),oxide,.49*tarnish)+vec3(.164,.092,.045)*worn,weight);
			polish=clamp(.44+.24*tarnish-.23*worn+.09*(beat-.5),.22,.76);
			height=.0016*beat+.0014*worn;
		}else if(piece>=2 && piece<=7){
			float edge=abs(abs(q.y-.481)-.032);
			float welt=(1.-smoothstep(.001,.004,edge))*(piece==2?1.:0.);
			float thread=welt*smoothstep(-.3,.2,sin(220.*uvp.x));
			vec3 leather=c*(.84+.2*fold+.14*stain+.045*ribs);
			leather=mix(leather,vec3(.41,.246,.112),thread*.75);
			c=mix(c,mix(leather,vec3(.064,.037,.019),mud*.52),weight);
			height=.0029*fold+.0012*welt+.00053*ribs;
			polish=clamp(.78+.13*stain-.16*welt-.09*fold,.52,.96);
		}else{
			c*=1.+weight*(.105*weave+.16*(fold-.5)+.049*ribs);
			height=.0022*fold+.00027*weave+.00054*ribs;
		}
		vec3 tx=dFdx(VERTEX), ty=dFdy(VERTEX);
		vec3 t1=cross(ty,NORMAL), t2=cross(NORMAL,tx);
		float ar=dot(tx,t1);
		vec3 g=sign(ar)*(t1*dFdx(height)+t2*dFdy(height))/max(abs(ar),.00000001);
		NORMAL=normalize(NORMAL-weight*g/(1.+3.*length(g)));
		ROUGHNESS=mix(rough,polish,weight);
	}
	ALBEDO=c;
	RIM=.26-.16*weight;
	RIM_TINT=.6;
	hand_wear(rest.xyz,vec3(0.,0.,1.),VERTEX,piece>=10?(bronze?3:2):(piece>=2 && piece<=7?5:6),.67,ALBEDO,ROUGHNESS,NORMAL);
}
