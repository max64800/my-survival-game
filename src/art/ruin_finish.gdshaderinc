varying vec3 ruin_local;
varying vec3 ruin_face;
varying flat float ruin_shift;

// Use object coordinates so deposits stay attached when a breakable moves.
// Derivatives run outside divergent material branches. No extra texture reads.
void weather_ruin(vec3 style,vec3 v,vec2 uv,inout vec3 c,inout vec3 n,
		inout float rough,inout float spec,inout float metal) {
	float tone=dot(c,vec3(.29,.60,.11));
	vec3 dx=dFdx(v),dy=dFdy(v);
	vec2 slope=vec2(dFdx(tone),dFdy(tone));
	float px=max(length(dx),length(dy));
	float closeup=1.-smoothstep(.006,.03,px);
	int k=int(style.x);
	if(k<0 || (k==0 && style.z>1.5)) return;
	vec3 p=ruin_local;
	float seed=style.y+ruin_shift*.22;
	vec3 f=abs(ruin_face);
	float rim=smoothstep(.015,.24,1.-max(max(f.x,f.y),f.z));
	float lip=rim*(.65+.35*ruin_face.y);
	float bed=sin(dot(p,vec3(6.7,12.3,8.6))+seed*6.);
	float brush=sin(dot(p,vec3(18.,-7.,12.))+bed*2.+tone*5.);
	float grain=.50+.30*bed+.20*brush;
	float foot=1.-smoothstep(.015,.31,p.y+.09*brush);
	float deposit=smoothstep(.32,.72,grain+.35*foot-.25*ruin_face.y);
	float variation=.89+.14*style.y+.11*grain;
	float height=.005;
	rough=.85;
	spec=.21;
	if(k==0) {
		vec3 moss=mix(vec3(.023,.063,.026),vec3(.30,.38,.066),smoothstep(.02,.34,tone+.075*brush));
		c=moss*(.82+.25*grain)+vec3(.065,.096,.012)*lip;
		rough=.95;
		height=.012;
	} else if(k==2) {
		c=mix(c,vec3(tone),.75)*vec3(.104,.098,.088);
	} else if(k==1 || k==4 || k==5) {
		vec3 tint=k==1 ? vec3(.58,.48,.51) : (k==4 ? vec3(.51,.50,.50) : vec3(.48,.59,.72));
		vec3 original=c;
		vec3 base=mix(c,vec3(tone),k==1?.21:.34)*tint;
		float green=smoothstep(.004,.05,c.g-c.r*.85)*style.z;
		float bloom=style.z*smoothstep(.60,.85,grain+foot*.23);
		float stain=style.z>1.5 ? 0. : max(green,bloom);
		base*=mix(vec3(1.),vec3(.50,.61,.54),.72*foot+.16*deposit);
		c=base*variation+vec3(.102,.082,.054)*lip;
		c=mix(c,vec3(.052,.106,.032)*(.72+tone*3.+.41*brush),stain*.91);
		c+=vec3(.036,.032,.022)*max(0.,ruin_face.y)*grain;
		height=.008;
		if(style.z>1.5) {
			// Keep the painted islands at their original size and colour.
			float mask=smoothstep(-.006,.016,original.g-original.r*.83);
			c=mix(c,original,mask);
			height*=1.-mask;
		}
	} else if(k==6 || k==7) {
		float line=sin(uv.x*89.+3.*sin(uv.y*7.+seed*8.)+tone*6.);
		float split=smoothstep(.78,.98,line)*closeup;
		c=mix(c,vec3(tone),.26)*vec3(.72,.57,.47)*variation;
		c*=1.-.26*split-.31*foot-.12*deposit;
		c+=vec3(.119,.066,.027)*(lip+(k==6?.39:.0));
		rough=.86-.12*lip;
	} else if(k==8 || k==9) {
		vec3 oxide=k==8 ? vec3(.037,.104,.079) : vec3(.123,.048,.018);
		c=mix(c*vec3(.69,.71,.76),oxide,deposit*.52);
		c+=lip*(k==8 ? vec3(.157,.086,.032) : vec3(.056,.058,.057));
		metal=mix(.44,.12,deposit);
		rough=.62+.24*deposit;
		spec=.28;
	} else {
		vec3 dye=k==3 ? vec3(.77,.70,.56) : (k==10 ? vec3(.54,.48,.40) : vec3(.72,.53,.46));
		c=c*dye*variation*(1.-.28*deposit)+vec3(.099,.076,.043)*lip;
		rough=k==11 ? .68 : .94;
		height=k==10 ? .003 : .006;
	}
	vec3 a=cross(dy,n), b=cross(n,dx);
	float det=dot(dx,a);
	vec3 grad=sign(det)*(a*slope.x+b*slope.y)/max(abs(det),.0000001);
	n=normalize(n-grad*min(height,.24/max(length(grad),.001)));
}
