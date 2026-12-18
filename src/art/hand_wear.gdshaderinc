// Workshop III. Tool cuts, grain and rubbed edges in metres, fixed to the mesh.
// 1 wood, 2 iron, 3 copper, 4 stone, 5 hide, 6 cloth, 7 fired clay, 8 organic, 9 bone.
vec3 hw_wear_hash(vec2 hw_tile){
	vec3 hw_h=fract(hw_tile.xyx*vec3(.1031,.103,.0973));
	hw_h+=dot(hw_h,hw_h.yzx+33.33);
	return fract((hw_h.xxy+hw_h.yzz)*hw_h.zyx);
}
void hand_wear(vec3 hw_pos, vec3 hw_face, vec3 hw_view_pos, int hw_medium, float hw_strength,
		inout vec3 hw_paint, inout float hw_matte, inout vec3 hw_normal){
	vec3 hw_dx=dFdx(hw_view_pos),hw_dy=dFdy(hw_view_pos);
	float hw_pixel=max(length(hw_dx),length(hw_dy));
	float hw_focus=1.-smoothstep(.008,.041,hw_pixel);
	vec3 hw_a=abs(hw_face);
	vec2 hw_st=hw_a.y>max(hw_a.x,hw_a.z)?hw_pos.xz:(hw_a.x>hw_a.z?hw_pos.zy:hw_pos.xy);
	float hw_tone=dot(hw_paint,vec3(.32,.56,.12));
	bool hw_metal=hw_medium==2 || hw_medium==3;
	bool hw_mason=hw_medium==4 || hw_medium==7;
	bool hw_fibre=hw_medium==5 || hw_medium==6 || hw_medium==8;
	float hw_size=hw_medium==1?1.2:(hw_mason?.68:1.84);
	vec2 hw_uv=hw_st*hw_size;
	// A broken wash over a broader terraced stain. No world-space texture sliding on tools.
	vec2 hw_island=hw_uv*vec2(3.6,4.7)+.37;
	vec2 hw_tile=floor(hw_island);
	vec2 hw_f=smoothstep(vec2(0.),vec2(1.),fract(hw_island));
	vec3 hw_pool=mix(mix(hw_wear_hash(hw_tile),hw_wear_hash(hw_tile+vec2(1.,0.)),hw_f.x),
				  mix(hw_wear_hash(hw_tile+vec2(0.,1.)),hw_wear_hash(hw_tile+1.),hw_f.x),hw_f.y);
	vec2 hw_cut_uv=mat2(vec2(.88,.475),vec2(-.475,.88))*hw_uv;
	hw_cut_uv*=vec2(5.,9.);
	hw_cut_uv+=.47*hw_pool.xz;
	vec2 hw_slot=floor(hw_cut_uv);
	vec3 hw_seed=hw_wear_hash(hw_slot);
	vec2 hw_q=fract(hw_cut_uv)-.5;
	float hw_run=1.-smoothstep(.09,.43,abs(hw_q.x));
	float hw_s=hw_q.y+(hw_seed.x-.5)*hw_q.x*1.72+.31*(hw_seed.y-.5)+.022*sin(hw_q.x*14.+hw_seed.z*6.);
	float hw_width=.013+min(.1,hw_pixel*hw_size*5.);
	float hw_mask=hw_run*smoothstep(.53,.91,hw_seed.z)*hw_focus*(hw_metal?1.:smoothstep(.24,.72,hw_pool.y));
	float hw_nick=(1.-smoothstep(.004,hw_width,abs(hw_s)))*hw_mask;
	float hw_glint=(1.-smoothstep(.003,hw_width,abs(hw_s-.036)))*hw_mask;
	float hw_grain=sin(hw_uv.x*84.+hw_pool.x*9.+2.*sin(hw_uv.y*8.)+hw_tone*3.);
	float hw_scar=abs(hw_pool.g-.42+.23*(hw_tone-.23)+hw_grain*.024);
	float hw_chip=(1.-smoothstep(.009,.038,hw_scar))*smoothstep(.36,.77,hw_pool.b)*hw_focus;
	float hw_dark=smoothstep(.37,.86,hw_pool.x+.27*(.3-hw_tone));
	float hw_rim=smoothstep(.055,.275,1.-max(hw_a.x,max(hw_a.y,hw_a.z)));
	float hw_base=1.-smoothstep(-.03,.28,hw_pos.y+.14*(hw_pool.b-.5));
	vec3 hw_c=hw_paint;
	float hw_height=.0012*(hw_tone+.45*hw_pool.y);
	if(hw_fibre){
		float hw_thread=sin(hw_uv.x*152.+3.*hw_pool.b)*sin(hw_uv.y*121.);
		float hw_ridges=hw_medium==6?hw_thread:(hw_medium==5?hw_grain*.63:hw_grain*.28);
		hw_c*=1.055-.19*hw_dark+.095*hw_ridges*hw_focus;
		hw_c+=vec3(.042,.03,.019)*hw_rim*hw_pool.y;
		hw_height+=.00037*hw_ridges*hw_focus;
	}else{
		hw_c*=1.072-.26*hw_dark-.19*hw_base*hw_dark;
		hw_c*=1.-hw_nick*.77-hw_chip*(hw_mason?.48:.21);
		vec3 hw_edge=hw_metal?vec3(.28,.24,.18):vec3(.163,.113,.068);
		hw_c+=hw_edge*(hw_glint*.78+hw_rim*(.047+.26*hw_pool.z));
		hw_height+=.0009*(hw_glint-1.7*hw_nick)-.0014*hw_chip;
		if(hw_metal){
			float hw_patina=smoothstep(.67,.96,hw_pool.b+.17*hw_dark-.34*hw_rim+.13*hw_grain);
			vec3 hw_oxide=hw_medium==3?vec3(.029,.107,.079):vec3(.092,.035,.014);
			hw_c=mix(hw_c,hw_oxide,.42*hw_patina);
			hw_matte=mix(hw_matte,clamp(.49+.28*hw_patina-.21*hw_rim-.15*hw_glint,.27,.88),hw_strength*.77);
		}else if(hw_medium==1){
			float hw_split=1.-smoothstep(.015,.18,hw_grain+1.);
			hw_c*=1.+(.08*hw_grain-.28*hw_split*hw_dark)*hw_focus;
			hw_height+=.00057*hw_grain*hw_focus;
		}else if(hw_mason){
			hw_c+=vec3(.056,.042,.029)*smoothstep(.55,.71,hw_pool.z)*(.4+hw_tone);
			hw_height+=.0023*hw_tone;
		}
	}
	float hw_weight=hw_medium>0?hw_strength*(.34+.66*hw_focus):0.;
	vec3 hw_u=cross(hw_dy,hw_normal),hw_v=cross(hw_normal,hw_dx);
	float hw_area=dot(hw_dx,hw_u);
	vec3 hw_slope=(hw_u*dFdx(hw_height)+hw_v*dFdy(hw_height))*sign(hw_area)/max(abs(hw_area),.00000001);
	hw_normal=normalize(hw_normal-hw_weight*hw_focus*hw_slope/(1.+2.7*length(hw_slope)));
	hw_paint=mix(hw_paint,hw_c,hw_weight);
}
