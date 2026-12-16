#include <cstring>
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
using P=unsigned char[3];
P b[9][900][1600],hall[941][1672],first[720][1280],otherFrame[720][1280];
double lim(double x){return clamp(x,0.,1.);}
double ease(double x){x=lim(x);return x*x*(3-2*x);}
void px(P &p,P *a,int w,double x,double y){
 int i=int(x),j=int(y);double u=x-i,v=y-j;
 a+=i+w*j;
 for(int k=0;k<3;k++)p[k]=((1-u)*a[0][k]+u*a[1][k])*(1-v)+((1-u)*a[w][k]+u*a[w+1][k])*v+.5;
}
double hit[]={.47,1.67,2.82,4.13};
double track(double t){
 double a=0;for(int i=0;i<3;i++)a+=ease((t-hit[i]-.064)/(hit[i+1]-hit[i]-.08));
 return 4+1110*(a/3*.80+.2*lim(t/5));
}
void fight(double t){
 double cam=track(t);
 int phases[4];
 for(int i=0;i<4;i++)phases[i]=int(t>=hit[i])+int(t>=hit[i]+.31+(i==3?.09:0));
 for(int x=0;x<W;x++){
  double X=cam+x*.428;int c=X<428?0:X<864?1:X<1150?2:3;
  int r=phases[c];double z=(r==0?3:r==1?316:630);
  for(int y=0;y<H;y++)px(screen[y][x],*hall,1672,X,z+y*.426);
 }
 rnd.seed(813);
 for(int i=0;i<4;i++){
  double d=t-hit[i],ox=160,oy=118;
  if(i==1){ox=650;oy=139;}
  if(i==2){ox=1090;oy=85;}
  if(i==3){ox=1228;oy=274;}
  if(d>-.07&&d<.32&&i!=2)dot((ox-cam)/.428,oy/.426,214,i?255:132,i?144:252,34,.73*exp(-sq(d/.083)));
  for(int j=0;j<77;j++){
   double u=d-R()*.069,vx=(R()-.5)*540,vy=-258*R(),vz=R()*.6,r=.5+R()*3;
   if(u<=0||u>.8)continue;
   double z=1-vz*u,xx=((ox-cam+vx*u)/.428-640)/z+640,yy=((oy+vy*u+460*u*u)/.426-360)/z+360;
   dot(xx,yy,r/z,i?255:110,i?176:235,i==2?115:31,(1-u)*.91,true,atan2(vy+920*u,vx-220),2.65);
  }
 }
}
void scene(int n,double t){
 if(n==1){memcpy(screen,first,sizeof first);return;}
 if(n==4){fight(t-13);return;}
 double w=1594,ox=2,oy=1;
 if(n==2){w=1270+314*ease((t-4.17)/.95);ox=10;oy=126-123*ease((t-4.17)/.95);}
 if(n==3){double f=ease((t-8)/4.75);w=1140+452*f;ox=4;oy=246*(1-f)+2;}
 if(n==7){double f=ease((t-23.65)/3.7);w=1590-390*f;ox=6+244*f;oy=2+94*f;}
 double sc=w/1280.;
 for(int y=0;y<H;y++)for(int x=0;x<W;x++)px(screen[y][x],*b[n],1600,ox+x*sc,oy+y*sc);
}
int main(){
 for(int n=2;n<=8;n++){char name[60];snprintf(name,60,"dnfboard%d",n);FILE*f=fopen(name,"rb");if(!f)return 1;
 if(n==4)fread(hall,1,sizeof hall,f);else fread(b[n],1,sizeof b[n],f);fclose(f);}
 double cuts[]={0,0,4,8,13,18,20.41667,22,27,31};
 for(int j=0;j<720;j++){
  double t=j/24.;if(j<96)fread(first,1,sizeof first,stdin);
  int n=1;while(t>=cuts[n+1])n++;
  scene(n,t);
  int m=(n<8&&cuts[n+1]-t<.32)?n+1:n;
  double d=t-cuts[m];
  if(m>1&&fabs(d)<.32){
   memcpy(otherFrame,screen,sizeof screen);scene(n==m?m-1:m,t);
   double a=ease((d+.32)/.64);
   for(int y=0;y<H;y++)for(int x=0;x<W;x++){
    double q=0,light=0;bool cold=m==2||m==3;
    if(m==4||m==5||m==3){
     double pos=(m==3?x:W-x)+.19*(y-360)+8*sin(y*.029);
     double f=pos-a*2070+373;q=lim(.5-f/110);light=lim(1-abs(f)/270);
    }else if(m==6){double f=(H-y)-a*1050+158;q=lim(.5-f/173);light=-.44*lim(1-abs(f)/157);}
    else if(m==7||m==8){q=a;light=exp(-sq(d/.126));}
    else {q=a;light=-.83*exp(-sq(d/.09));}
    for(int k=0;k<3;k++){
     double w=n==m?q:1-q,c=otherFrame[y][x][k]*w+screen[y][x][k]*(1-w),glow=cold?(k==0?45:234):(k==0?255:k==1?155:67);
     screen[y][x][k]=light<0?c-light*(glow-c):c*(1-light)+light*(k==2?19:6);
    }
   }
  }
  if(n>=2&&n<8){
   rnd.seed(19);
   for(int i=0;i<125;i++){
    double z=R()*1.5+.51,x=fmod(2000+1800*R()-t*29/z-(n==4?track(t-13)/z:0),1800)-180,y=795-fmod(830*R()+t*60/z,830);
    double p=sin(t*3+i)*.42+.49;dot(x,y,(1+R()*3.4)/z,n==3?25:255,185,n==3?255:47,p*.94);
   }
   if(n==2&&t<4.96)for(int i=0;i<140;i++){
    double dt=t-4.42-R()*.12,dx=(R()-.5)*815,dy=R()*511;
    if(dt>=0)dot(742+dt*dx,350-dt*dy+726*dt*dt,2+R()*4,19,252,234,1-dt*1.8,true,atan2(-dy+1452*dt,dx),1.9);
   }
  }
  fwrite(screen,1,sizeof screen,stdout);
 }
}
