#include "core.hlsli"
// Geometric lettering drawn with a continuous counter, cut S and a steep-sided A.
// The P counter is also the optical axis in the camera move into the second shot.
float dP(float2 p){
    float2 q=p-float2(.265,.173);
    float a=min(box(p-float2(.091,0),float2(.091,.471)),min(box(p-float2(.134,.173),float2(.134,.298)),max(-q.x-.067,length(q)-.298)));
    float b=min(box(p-float2(.226,.173),float2(.044,.137)),max(-q.x-.05,length(q)-.137));
    return max(a,-b);
}
float dH(float2 p){
   float2 q=p-float2(.302,0);
   return min(box(float2(abs(q.x)-.212,q.y),float2(.09,.471)),box(q,float2(.23,.086)));
}
float dA(float2 p){
    float x=abs(p.x-.341);
    float outside=max(x-(.220-.258*p.y),abs(p.y)-.471);
    float inside=(.055-.248*p.y)-x;
    return max(outside,min(inside,max(-.257-p.y,p.y+.105)));
}
float dS(float2 p){
   return (.5-mono(p,float2(.301,0),float2(.602,.968),TEss))*.004;
}
float dE(float2 p){
    return min(min(box(p-float2(.089,0),float2(.089,.471)),box(float2(p.x-.267,abs(p.y)-.389),float2(.267,.082))),
    box(p-float2(.247,.008),float2(.247,.076)));
}
float brand(float2 p,float u){
   float d=1e4;
   [unroll]for(int j=0;j<5;j++){
      float2 q=p;
      q.y-=lerp(-1.74,0.,soft(-.99+.058*j,-.33+.058*j,u))+.018*sin(3.64*u+j*1.46);
      q.x-=q.y*.035;
      float dist=j==0?dP(q+1.571*ex):j==1?dH(q+.962*ex):j==2?dA(q+.322*ex):j==3?dS(q-.388*ex):dE(q-1.039*ex);
      if(j!=3)dist=(.5-coverage(dist))*.004;
      d=min(dist,d);
   }
   return d;
}
float4 Backdrop(float4 pos:SV_POSITION):SV_TARGET{
   float2 xy=coord(pos);
   float u=t>13.?t-16.:t;
   float trans=expo(-2.,-1.57,u);
   float hold=soft(-1.02,-.38,u);
   float enter=soft(1.39,2.13,u);
   float zoom=exp2(4.65*acceler(1.31,2.,u))*(1.+.011*sin(3*u));
   float2 center=float2(-1.300,.173+.018*sin(3.64*u));
   float2 p=rot(xy/zoom,-.116*enter)+center*soft(1.24,1.944,u);
   float3 c=stock(xy);
   float2 orbit=rot(p,-.247-.044*cos(u*2.3));

   float guide=waveguide(orbit,float2(1.588,.535),.0018);
   float angle=atan2(orbit.y/.535,orbit.x/1.588);
   float sweep=.5+.5*sin(17*angle+.5);
   float guide2=waveguide(orbit,float2(1.626,.56),.00078)*sstep(.075,.108,sweep);
   float2 dotp=float2(1.588,.535)*vec(u*2.41-1.116);
   float show=soft(-1.66,-.89,u)*(1.-soft(1.21,1.69,u));
   c=lerp(c,black,.56*guide2*show);
   c=lerp(c,ruby,guide*show);
   float2 track=float2(1.588,.535)*vec(u*2.41-1.72);
   mercury(c,orbit-track,max(.0001,(.061+.025*saturate(sin(u*2.41-1.72)))*show),u*3.,.87);
   float2 start=float2(1.065-.866*u,-.247+.534*sin(3.11*u));
   float flight=soft(.46,1.523,u);
   float2 orb=lerp(start,center,flight);
   orb.y+=.074*sin(10*u)*pulse(.9,.45,u);
   orb=lerp(float2(.061,-.11)*(1.-trans)+vec(2.7*u)*.053,orb+float2(-.039,.136)*pulse(-.43,.225,u),soft(-1.15,-.19,u));
   float R=lerp(.323,.096,soft(.69,1.49,u))+.063*pulse(.26,.52,u)+.032*sin(u*4.1)*(1.-hold);
   R+=.18*(1.-trans)-.029*(1.-hold);R*=1.-.45*enter;


   float ao=exp(-sq(length((p-orb-float2(.035,-.058))/R))*.72);
   c*=1.-.18*ao;
   float2 q=p;
   float dp=brand(q,u);
   float word=dp>.002?0:(dp<-.002?1:saturate(.5-dp/.004));
   float fade=1.-soft(-1.093,-.514,u);
   float2 titleSize=float2(1.044,1.067)*(1.108-.108*trans);
   float spread=.951+.184*(1.-trans)+.127*soft(-1.36,-.62,u);
   float k=mono(p,float2(-spread,-.006),titleSize,TCn)+mono(p,float2(spread,-.006),titleSize,TInk);
   c=lerp(c,black,k*fade);

   c=lerp(c,deep+.016*float3(1.,.84,.67)*saturate(.5+p.y),word);
   float meta=(1.-soft(1.245,1.47,u))*soft(-1.99,-1.69,u);
   float3 printer=black*.86;
   float glyphs=mark(p-float2(-1.483,.754),.082,u*1.9);
   glyphs+=leftLabel(p,float2(-1.341,.754),.075,TPxs);
   glyphs+=rightLabel(p,float2(1.54,.754),.053,TIndex);
   float lower=1.-soft(-1.025,-.68,u)+soft(-.271,-.046,u);
   glyphs+=leftLabel(p,float2(-1.553,-.795),.052,TSmall)*lower;
   glyphs+=rightLabel(p,float2(1.54,-.795),.095,TPhaseIt)*(1.-soft(-1.025,-.68,u)+soft(-.135,-.009,u));
   c=lerp(c,printer,saturate(glyphs)*meta);
   float rg=waveguide(orbit,float2(1.588,.535),.0026);
   float halfRing=sstep(.09,-.05,orbit.y);
   c=lerp(c,ruby,rg*show*halfRing);
   float2 loc=(p-orb)/R;
   float3 shiny=sphereColor(loc,u*2.91+.5+0.0800*(1.-soft(-2.,-1.1,u)),1.);
   shiny=lerp(shiny,shiny*float3(1.,.19,.035)+float3(.38,.028,0),1.-soft(-1.37,-.77,u));
   c=lerp(c,shiny,disk(loc,1.));
   c=lerp(c,ruby,.98*disk(orbit-dotp,.032)*show);
   float2 sat=orb+rot(float2(R+.15-.075*enter,.02),-.34+u*3.54);
   mercury(c,p-sat,max(.000001,(.032+.018*sin(3.*u))*(1-enter)*soft(-1.26,-.72,u)),5.*u,.9);
   if(u>1.46){
      float2 v=p-center;
      float circle=disk(v,.126);
      float3 lens=deep+float3(.011,.012,.019)*cos(length(v)*121.);
      c=lerp(c,lens,circle*soft(1.46,1.79,u));
      float halo=edge(v,.136,.00081)+edge(v,.111,.00048);
      c=lerp(c,white,.71*saturate(halo)*enter);

      float rr=lerp(R*zoom,.75,soft(1.76,2.,u));
      float2 z=(p-center)/(rr/zoom);
      c=lerp(c,sphereColor(z,u*3+.47,.5),disk(z,1.)*soft(1.46,1.79,u));
   }
   if(u< -1.724){
       float reveal=soft(-2.,-1.72,u);
       float2 z=rot(p-orb,.31);
       float dOpen=length(z*float2(1.,1.+.417*reveal));
       float goal=R+2.56*reveal;
       float3 shell=deep+.016+white*.34*hair(dOpen-goal-.024-.133*reveal,.0015);
       c=lerp(shell,c,coverage(dOpen-goal));
   }
   return float4(c,1);
}
float4 Composite(float4 pos:SV_POSITION):SV_TARGET{return sampleOut(fromScreen(pos));}
