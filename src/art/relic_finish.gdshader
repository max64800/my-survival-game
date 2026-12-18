shader_type spatial;
render_mode cull_disabled;
uniform vec4 pigment:source_color;
uniform float alloy;
uniform float heat;
uniform float flare;
uniform float spectral;
uniform float phase;
uniform int shell=0;
varying vec3 p;
varying vec3 face;
float grit(vec3 v){
 v=fract(v*vec3(.1031,.103,.0973));
 v+=dot(v,v.yxz+33.33);
 return fract((v.x+v.y)*v.z);
}
float grain(vec3 v){
 vec3 a=floor(v),b=fract(v);b=b*b*(3.-2.*b);
 return mix(mix(mix(grit(a),grit(a+vec3(1,0,0)),b.x),mix(grit(a+vec3(0,1,0)),grit(a+vec3(1,1,0)),b.x),b.y),
 mix(mix(grit(a+vec3(0,0,1)),grit(a+vec3(1,0,1)),b.x),mix(grit(a+vec3(0,1,1)),grit(a+vec3(1,1,1)),b.x),b.y),b.z);
}
void vertex(){
 p=VERTEX;face=NORMAL;
 float f=shell==0?smoothstep(.03,.4,-p.y):0.;
 VERTEX.x+=f*(.019+.034*spectral)*sin(phase*3.2+p.y*9.+p.x*8.);
 VERTEX.z+=f*(.017+.061*spectral)*cos(phase*2.6+p.y*7.+p.z*6.);
}
void fragment(){
 vec3 q=p*vec3(13.,19.,12.);
 float stroke=grain(q+grain(0.34*q)*2.);
 float patina=grain(q*.38)+.29*stroke;
 float fleck=grain(2.8*q);
 vec3 paint=pigment.rgb*(.56+.47*stroke+.18*fleck+.32*face.y);
 paint=mix(paint,vec3(.029,.048,.038),alloy*.48*smoothstep(.65,.99,patina));
 paint+=vec3(.22,.14,.06)*alloy*smoothstep(.68,.84,fleck)*max(.0,face.y);
 if(shell==1 && p.z<0.) {
  float z=-p.z+0.061*abs(sin(p.x*9.))+.009*stroke;
  float vein=abs(fract(z*14.)-.5);
  float border=smoothstep(.36,.46,vein)*smoothstep(.08,.17,p.y);
  paint=mix(paint,vec3(.34,.146,.047)*(.56+stroke),border*.72);
  paint*=.74+.39*smoothstep(.08,.19,p.y);
  float spot=length(vec2(abs(p.x)-.067,z-.185)*vec2(1.,.58));
  paint+=vec3(.43,.215,.057)*(1.-smoothstep(.009,.013,spot))*smoothstep(.12,.185,p.y);
 }
 if(shell==2) {
  paint=mix(paint,vec3(.21,.098,.03)*(.53+stroke),smoothstep(.044,.089,p.y)*.81);
  paint*=.58+.68*smoothstep(-.10,.05,p.y);
 }
 float rim=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
 ALBEDO=paint; METALLIC=alloy; ROUGHNESS=.82-.38*alloy+.105*(fleck-.5);
 EMISSION=pigment.rgb*(heat*(.74+.45*stroke+flare*1.65)+spectral*(rim+.12));
}
