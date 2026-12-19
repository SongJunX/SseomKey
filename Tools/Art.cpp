// Render the original heart characters and the app icon. No external assets.
#include <cmath>
#include <cstdio>
#include <algorithm>
#include <vector>
#include <CoreGraphics/CoreGraphics.h>
#include <ImageIO/ImageIO.h>
using namespace std;
struct C { double r,g,b;
 C operator+(C a) const{return {r+a.r,g+a.g,b+a.b};}
 C operator*(double a) const{return {r*a,g*a,b*a};}
};
double sq(double x){return x*x;}
double sat(double x){return max(0.,min(1.,x));}
double bell(double x,double y,double w,double h){return exp(-sq(x/w)-sq(y/h));}
C mix(C a,C b,double f){return a*(1-sat(f))+b*sat(f);}
C white{255,254,249}, brown{69,29,44}, blush{255,74,112};
int mood;
C colors[]={{255,96,124},{255,181,55},{255,100,139},{169,137,250},{77,196,182}};
double profile(double x, double y) {
 double u=sqrt(x*x+.004);
 return 1.-pow(u,2.08)-sq((y-.55*pow(u,.61)+.265)/.88);
}
double z(double x,double y){return sqrt(max(0.,profile(x,y)))*.71;}
C shade(double x,double y,C c) {
 double nx=z(x-.0001,y)-z(x+.0001,y),ny=z(x,y-.0001)-z(x,y+.0001),nz=.0002;
 double l=sqrt(nx*nx+ny*ny+nz*nz);nx/=l;ny/=l;nz/=l;
 double d=ny*.68-nx*.50+nz*.53;
 double edge=pow(1.-nz,2);
 c=mix(c,C{c.r*.91,c.g*.39,c.b*.69},.66*sat(.52-d)+.16*(1-y));
 c=mix(c,white,.23*sat(d)+.20*sat(y)+.16*edge);
 c=c+ C{255,177,202} * (.22*pow(sat(.64*nx-.73*ny+.24*nz),6)+.085*edge);
 double gloss=pow(sat(-.39*nx+.57*ny+.722*nz),27);
 double spec=pow(sat(-.39*nx+.57*ny+.722*nz),135);
 return mix(c,white, .29*gloss+.52*spec+.29*pow(sat(.58*nx+.73*ny+.36*nz),58));
}
C face(double x,double y) {
 C c=shade(x,y,colors[mood]);
 x+=mood==0?.075:0; y+=.017;
 double a=abs(x), dx=a-.33;
 c=mix(c,blush, .7*bell(a-.51,y+.115,.165,.092));
 double eye=hypot(dx,max(0.,abs(y-.095)-.046))-.052;
 if(mood==1 || (mood==3 && x>0))eye=hypot(max(0.,abs(dx)-.083),y-.125+6*dx*dx)-.031;
 if(mood==4)eye=hypot(max(0.,abs(dx)-.083),y-.105-5*dx*dx)-.029;
 if(eye<0) return mix(brown,white,.22*bell(dx+.024,y-.141,.043,.045));
 if(mood==2 && a<.159 && y<-.011 && y>-.173+6.3*x*x) return hypot(x+.02,y+.198)<.1?blush:brown;
 if(mood==3 && a<.18 && y<.035 && y>-.17+6.3*x*x) return hypot(x-.03,y+.19)<.13?blush:brown;
 if(hypot(max(0.,a-.117),y+.091-4*sq(min(.117,a)))<.031) return brown;
 return c;
}
void render(const char* file,int n,int v){
 bool icon=v==5, star=v==6;
 mood=icon?0:v;
 vector<unsigned char> p(n*n*4);
 for(int j=0;j<n;j++)for(int i=0;i<n;i++){
  double u=(2.*i-n)/n,b=(n-2.*j)/n;
  C c={};double alpha=0;
  if(icon){
   alpha=1;c=mix(C{255,54,96},C{255,155,154},b*.57+.51-u*.23);
   double x=u*.99+b*.14,y=b*.99-u*.14-.059;
   double body=hypot(max(0.,abs(x)-.33),max(0.,abs(y)-.215))-.47;
   double t=sat((-.48-y)*3.15),tail=abs(x+.19+.25*t)-.28+.27*t;
   double d=min(body,max(max(y+.43,-y-.79),tail));
   c=mix(c,C{182,12,44},.28*exp(-abs(d)/.047)*(y<0?1:.22));
   if(d<0)c=mix(C{255,224,225},white,.27+.62*sat(-d/.06)+y*.35);
   c=mix(c,C{255,104,116},.36*bell(x,y+.12,.49,.39));
  }
  double s=icon?.587:.96,x=u/s,y=(b-(icon?.061:.025))/s;
  if(star) {
   double d=pow(abs(x)*1.12,.56)+pow(abs(y),.56);
   if(d<1){c=mix(C{255,153,39},C{255,232,116},.52+.5*y-.55*x+.3*(1-d));alpha=1;}
  } else if(profile(x,y)>0){
   alpha=1;c=face(x,y);
  }
  int a=(j*n+i)*4;p[a]=min(255.,c.r);p[a+1]=min(255.,c.g);p[a+2]=min(255.,c.b);p[a+3]=alpha*255;
 }
 auto cs=CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
 auto ctx=CGBitmapContextCreate(p.data(),n,n,8,n*4,cs,icon?kCGImageAlphaNoneSkipLast:kCGImageAlphaPremultipliedLast);
 auto img=CGBitmapContextCreateImage(ctx);
 auto url=CFURLCreateFromFileSystemRepresentation(nullptr,(UInt8*)file,strlen(file),false);
 auto dest=CGImageDestinationCreateWithURL(url,CFSTR("public.png"),1,nullptr);
 CGImageDestinationAddImage(dest,img,nullptr);CGImageDestinationFinalize(dest);
 CFRelease(dest);CFRelease(url);CGImageRelease(img);CGContextRelease(ctx);CGColorSpaceRelease(cs);
}
int main(){const char *names[]={"Muse","Warm","Flirt","Play","Calm","Icon","Star"};
for(int i=0;i<7;i++){char path[100];snprintf(path,sizeof(path),".work/%s.png",names[i]);render(path,i==5?1024:i?300:640,i);}}
