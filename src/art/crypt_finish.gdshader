shader_type spatial;
render_mode cull_disabled;
uniform sampler2D painted:source_color,filter_linear_mipmap_anisotropic,repeat_enable,hint_default_white;
uniform vec4 dye:source_color=vec4(1.);
uniform vec4 trim:source_color=vec4(0.7,0.47,0.22,1.);
uniform int family;
uniform int detail;
uniform vec3 lower;
uniform vec3 span;
varying vec3 rest;
void vertex(){
 rest=lower+COLOR.rgb*span;
}
float hash(vec3 q){
 q=fract(q*vec3(.1031,.0973,.1087));
 q+=dot(q,q.zxy+31.32);
 return fract((q.x+q.y)*q.z);
}
float pigment(vec3 q){
 vec3 p=floor(q),f=fract(q);f=f*f*(3.-2.*f);
 vec2 b=vec2(1.,0.);
 return mix(mix(mix(hash(p),hash(p+b.xyy),f.x),mix(hash(p+b.yxy),hash(p+b.xxy),f.x),f.y),
 mix(mix(hash(p+b.yyx),hash(p+b.xyx),f.x),mix(hash(p+b.yxx),hash(p+1.),f.x),f.y),f.z);
}
float line(float x,float w){
 float aa=max(fwidth(x),.0007);
 return 1.-smoothstep(w-aa,w+aa,abs(x));
}
void fragment(){
 vec3 p=rest;
 vec3 unit=(p-lower)/span;
 vec3 base=texture(painted,UV).rgb*dye.rgb;
 float stain=pigment(p*vec3(14.,9.,15.));
 float brush=pigment(p*vec3(38.,61.,28.)+stain*2.);
 float scuff=pigment(p*vec3(108.,171.,90.));
 float metal=family==2?1.:0.;
 float wear=0.;
 float rough=.76;
 vec3 albedo=base*(.64+.47*stain+.37*brush+.16*scuff);
 if(family==1){
  albedo=mix(albedo,vec3(.69,.54,.325),.14+.17*brush);
  albedo*=.73+.29*unit.y+.17*stain;
  albedo*=1.-.31*smoothstep(.63,.8,pigment(p*vec3(121.,19.,109.)));
 }else if(family==2){
  rough=.49;
  albedo=mix(albedo,vec3(.055,.098,.085),.51*smoothstep(.52,.83,stain));
  wear=smoothstep(.66,.86,scuff)*smoothstep(.44,.76,brush);
  albedo+=trim.rgb*wear*.52;
 }else if(family==3 || family==4){
  float leather=family==4?1.:0.;
  rough=.91-.24*leather;
  float crease=sin(49.*p.x+3.*stain+7.*p.y+18.*p.z);
  albedo*=.83+.16*crease+.11*brush;
  albedo+=vec3(.028,.017,.009)*scuff;
  float x=p.x,y=p.y-lower.y;
  if(detail==1){
   float edge=min(.245-.056*unit.y-abs(x),y-.017);
   float seam=line(edge-.013,.0018);
   float thread=line(edge-.024,.0018)*smoothstep(-.4,.1,sin((x+y)*302.));
   albedo*=1.-.65*seam;
   albedo+=trim.rgb*(.49*thread+.55*line(length(vec2(x,y-.405))-.063,.003));
   float knot=abs(x)+abs(y-.405);
   albedo=mix(albedo,trim.rgb*.63,line(knot-.041,.004));
   albedo*=.7+.3*smoothstep(.0,.28,y);
  }
  if(detail==2 || detail==3){
   float u=atan(p.x,p.z-.13)*.157;
   float hem=detail==2?(.065+.03*cos(u*16.)):.047;
   float y0=y-hem;
   float edge=line(y0,.003)+line(y0-.028,.0015);
   float lozenge=line(abs(fract(u*24.)-.5)*.032+abs(y0-.014)-.013,.002);
   albedo=mix(albedo,trim.rgb*(.43+.47*brush),clamp(edge+lozenge,0.,1.)*.82);
  }
 }
 if(detail==4){
  float rim=line(unit.y-.19,.014)+line(unit.y-.25,.006)+line(unit.y-.77,.012);
  float u=atan(p.x,p.z-.14);
  float inlay=line(abs(fract(u*3.82)-.5)*.42+abs(unit.y-.49)-.18,.018);
  albedo=mix(albedo,trim.rgb*(.51+brush),clamp(rim+inlay,0.,1.)*.82);
 }
 ALBEDO=albedo;
 METALLIC=.52*metal;
 ROUGHNESS=clamp(rough+.22*(brush-.5)-.21*wear,.28,.98);
}
