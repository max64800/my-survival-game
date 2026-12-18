varying vec3 shop_pos;
varying vec3 shop_axis;

// All masks are in model space. Keep lid hinges and moving items free of world-space drift.
void hand_finish(vec3 style, vec3 v, vec2 uv, inout vec3 c, inout vec3 n,
		inout float rough, inout float spec, inout float metal,inout vec3 light){
	vec3 dx=dFdx(v),dy=dFdy(v);
	float tone=dot(c,vec3(.35,.51,.14));
	vec2 slope=vec2(dFdx(tone),dFdy(tone));
	float detail=1.-smoothstep(.004,.032,max(length(dx),length(dy)));
	int kind=int(style.x);
	if(kind<0) return;
	vec3 p=shop_pos, axis=abs(shop_axis);
	float y=smoothstep(.0,.55,p.y);
	float up=smoothstep(-.1,.95,shop_axis.y);
	float bevel=clamp((1.-max(axis.x,max(axis.y,axis.z)))*4.,0.,1.);
	float cut=clamp(.5+2.2*(tone-.19),.12,1.);
	float facet=sin(7.*p.x+9.*p.z+tone*3.);
	float wash=.74+.19*y+.12*up;
	float bump=.0028;
	if(kind==1){
		// Broad timber figure and cut streaks following the grain of the original sheet.
		float grain=uv.x*66.+2.1*sin(uv.y*5.3+style.y*6.)+tone*3.;
		float line=sin(grain+.68*sin(2.*grain));
		float sap=.5+.5*sin(uv.x*14.+style.y*6.+tone*4.);
		vec3 wood=mix(c,vec3(tone),.29)*mix(vec3(.48,.31,.26),vec3(1.02,.79,.60),.36*style.y+.64*sap);
		c=wood*(.86+.22*cut+.101*line*detail)+vec3(.067,.036,.017)*bevel*cut;
		c+=vec3(.013,.01,.014)*(1.-cut);
		rough=.77-.17*bevel;
		spec=.23;
	}else if(kind==2 || kind==3){
		float brass=kind==3?1.:0.;
		vec3 low=mix(vec3(.014,.019,.03),vec3(.068,.022,.009),brass);
		vec3 hi=mix(vec3(.243,.282,.318),vec3(.644,.285,.083),brass);
		float worn=clamp(.14+.65*cut+.23*bevel+.12*up+.08*facet,0.,1.);
		c=mix(low,hi,worn*worn)*.78+c*.23;
		c+=mix(vec3(.09,.105,.131),vec3(.19,.094,.031),brass)*bevel;
		rough=.62-.27*worn;
		metal=.55;
		spec=.41;
		bump=.0016;
	}else if(kind==4){
		float bed=sin(p.y*29.+2.*facet+tone*8.);
		vec3 slate=mix(vec3(.046,.047,.06),vec3(.36,.317,.266),smoothstep(.035,.57,tone));
		c=mix(c,slate,.64)*(.74+.18*up+.098*bed);
		c+=vec3(.083,.069,.043)*bevel*cut;
		rough=.88-.17*bevel;
		bump=.006;
	}else if(kind==5){
		c=mix(c,vec3(tone),.14)*vec3(.89,.69,.59)*(.83+.19*cut);
		c+=vec3(.063,.038,.017)*bevel;
		rough=.68;
	}else if(kind==6){
		float twill=sin(uv.x*142.+sin(uv.y*125.));
		c*=.83+.15*up+.085*twill*detail;
		rough=.96;
	}else if(kind==7){
		c*=vec3(.87,.61,.5)*(.89+.14*facet);
		c+=vec3(.074,.039,.02)*bevel;
		rough=.8;
	}else if(kind==8){
		c*=vec3(.56,.35,.26);
		light+=vec3(1.,.19,.011)*(.85+cut);
	}else if(kind==9){
		c=mix(c,vec3(.012,.011,.017),.58);
	}else{
		c*=.86+.23*cut;
		c+=vec3(.038,.029,.017)*bevel*cut;
	}
	c*=wash;
	vec3 a=cross(dy,n),b=cross(n,dx);
	float det=dot(dx,a);
	vec3 grad=sign(det)*(a*slope.x+b*slope.y)/max(abs(det),.0000001);
	n=normalize(n-grad*bump*detail/(1.+.034*length(grad)));
}
