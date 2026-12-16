#include <cmath>
#include <algorithm>
#include <cstdio>
#include <random>
using namespace std;
const int W=1280,H=720;
unsigned char img[16][H][W][3],screen[H][W][3];
mt19937 rnd;
double R(){return generate_canonical<double,24>(rnd);}
double sq(double x){return x*x;}
void dot(double x,double y,double rad,double r,double g,double b,double alpha,bool add=true,double angle=0,double stretch=1){
 double si=sin(angle),co=cos(angle),d=rad*stretch;
 for(int j=max(0,int(y-d));j<=min(H-1,int(y+d));j++)
 for(int i=max(0,int(x-d));i<=min(W-1,int(x+d));i++){
 double u=((i-x)*co+(j-y)*si)/d,v=((j-y)*co-(i-x)*si)/rad,f=1-u*u-v*v;
 if(f<=0)continue;
 double a=alpha*(add?f*f:min(1.,f*5)),c[]={r,g,b};
 for(int k=0;k<3;k++){auto &p=screen[j][i][k];double q=add?p+(255-p)*c[k]*a/255:p*(1-a)+c[k]*a;p=clamp(q,0.,255.);}
 }}
int main(){
 if(fread(img,1,sizeof img,stdin)!=sizeof img)return 1;
 int keys[]={0,7,14,20,25,29,33,37,40,45,51,57,63,70,78,86};
 for(int frame=0;frame<96;frame++){
 double t=frame/24.;int id=upper_bound(keys,keys+16,frame)-keys-1;
 double push=1+.044*(1-cos(t*.785))+.024*exp(-sq((t-1.65)/.19));
 double jolt=frame>32?sin((frame-32)*1.6)*7*exp(-(frame-33)*.18):0;
 for(int y=0;y<H;y++)for(int x=0;x<W;x++){
 double X=650+(x-650)/push,Y=340+(y-340+jolt)/push;
 int i=clamp(int(X),0,W-2),j=clamp(int(Y),0,H-2);double u=X-i,v=Y-j;
 for(int k=0;k<3;k++){
 auto a=img[id];double val=(1-v)*((1-u)*a[j][i][k]+u*a[j][i+1][k])+v*((1-u)*a[j+1][i][k]+u*a[j+1][i+1][k]);
 screen[y][x][k]=clamp(val+.5,0.,255.);
 }}
 double flash=exp(-sq((t-1.31)/.18))+.21*exp(-sq((t-.67)/.2));
 dot(407,280,295,12,191,226,flash*.52);dot(515,195,126,90,245,221,.32*flash);
 dot(96-555*(push-1),534,297,250,97,9,.32+.053*sin(13*t)+.026*sin(37*t));
 rnd.seed(129);
 for(int i=0;i<520;i++){
 double a=R(),b=R(),c=R(),d=R(),e=R(),h=R(),p=R(),z=R();
 if(i<75){
 double l=fmod(t*.33+a,1.);double x=90+105*(b-.5)+l*62+14*sin(7*l+20*c),y=515-399*l;dot(x,y,1+2*d,255,154,52,.7*sin(l*3.14));
 }else if(i<245){
 double l=t-(.91+.59*a);if(l<0||l>1.6)continue;
 double k=1/(1.34-.47*l*d),x=640+(-110-172*b-l*(50+488*e))*k,y=360+(-298+307*b-(55+346*c)*l+695*l*l)*k;
 double radius=k*(.9+11*pow(h,5)),ang=p*9+l*(4+e*9);
 if(i%3==0){double glow=clamp(1-l*1.7,0.,1.);dot(x,y,11*k,0,230,230,.47*glow);dot(x,y,3*k,85,255,255,glow);}
 else {dot(x,y,radius,56,54,66,.99,false,ang,1.58);dot(x-radius*.45,y-radius*.36,.47*radius,195,144,102,.79,false,ang,1.44);}
 }else{
 double l=t-(1.535+.34*a);if(l<0||l>1.37)continue;
 double k=1/(1-.22*d*l),x=568-33*a-(143+391*b)*l*k,y=454+25*a+(235*c-68)*l+(65+178*z)*l*l;
 double fade=min(1.,l*13)*max(0.,1-l*.84);
 if(i%4==0)dot(x,y,13+64*l,172,129,107,fade*.064,false);
 else dot(x,y,1.4+2.6*h,185+62*e,153+50*e,117+48*e,fade*.83,false,-.44,1.38);
 }}
 fwrite(screen,1,sizeof screen,stdout);
 }}
