#define Backdrop SourceBG
#define Composite SourceFG
#include "title.hlsl"
#undef Backdrop
#undef Composite
// Portrait lockup. The ball replaces the sixth glyph on the baseline.
float glyphAt(float2 p,float2 center,int j,float u){
  float rise=soft(-.97+.047*j,-.40+.047*j,u);
  float2 q=(p-center)/float2(.643,.416);
  q.x-=q.y*.018;
  q.x-=(1.-rise)*((j&1)==0?-1.:1.)*1.71;
  q.y-=.012*sin(u*4.+float(j));
  if(j==3)return mono(q,0.,float2(.602,.968),TEss);
  return coverage(j==0?dP(q+.281*ex):j==1?dH(q+.302*ex):j==2?dA(q+.341*ex):dE(q+.267*ex));
}
float4 Backdrop(float4 pos:SV_POSITION):SV_TARGET{
  float2 xy=coord(pos);
  float u=t>13.?t-16.:t;
  float enter=soft(1.42,2.05,u);
  float2 hole=float2(-.228,.557+.004*sin(4.*u));
  float zoom=exp2(4.59*acceler(1.26,1.998,u));
  float2 p=rot(xy/zoom,.16*enter)+hole*soft(1.19,1.88,u);
  float3 c=stock(xy);
  float mask=1.-soft(1.23,1.47,u);
  float fade=soft(-1.77,-1.,u)*mask;
  float2 q=rot(p,.276+.11*sin(u*2.7));
  float2 oval=float2(.416,.733);
  float g=waveguide(q,oval,.00121);
  float sash=waveguide(q,oval*1.031,.00064);
  c=lerp(c,ruby,g*fade);
  c=lerp(c,deep,sash*fade*.47);
  float3 dark=black*.68;
  float2 top=float2(-.214,.487);
  float m=glyphAt(p,top,0,u)+glyphAt(p,float2(.201,.487),1,u);
  m+=glyphAt(p,float2(-.196,.055),2,u)+glyphAt(p,float2(.244,.055),3,u);
  m+=glyphAt(p,float2(-.225,-.376),4,u);
  float ctr=soft(-2.,-1.61,u);
  float2 z=p+ey*.004;
  float cn=label(z,float2(-.018,.481),.51,TCn)+label(z,float2(-.013,-.423),.506,TInk);
  c=lerp(c,dark,saturate(m+cn*(1.-soft(-1.16,-.62,u))));
  float small=mark(p-float2(-.374,.807),.047,u*2.1)+leftLabel(p,float2(-.293,.808),.046,TPxs);
  small+=rightLabel(p,float2(.398,.809),.04,TIndex);
  small+=leftLabel(p,float2(-.428,-.793),.031,TSmall)+rightLabel(p,float2(.391,-.776),.064,TPhaseIt);
  c=lerp(c,black,saturate(small)*mask*soft(-1.88,-1.71,u));
  c=lerp(c,ruby,sstep(.02,-.04,q.x)*g*fade);
  float k=soft(-1.02,-.27,u);
  float2 home=float2(.061,-.11)*(1.-ctr)+vec(2.7*u)*.053*lerp(1.,.56,ctr);
  float2 loc=lerp(home,float2(.187+.046*sin(u*4.65),-.377+.067*sin(4.91*u)),k);
  float travel=soft(.11,1.469,u);
  loc=lerp(loc,hole,travel);
  loc+=float2(.182*sin(7.*travel),.053*sin(12*travel))*sin(PI*travel);
  float R=lerp(.171+.034*k,.0417,soft(.583,1.434,u))+.292*(1.-ctr);
  R+=.047*pulse(.477,.169,u);
  float2 v=(p-loc)/R;
  float3 shiny=sphereColor(v,2.91*u+.5+.080*(1.-ctr),1.);
  shiny=lerp(shiny,shiny*float3(1.,.19,.035)+float3(.38,.028,0),1.-soft(-1.38,-.775,u));
  c=lerp(c,shiny,disk(v,1));
  float2 moon=oval*vec(u*2.8-.78);
  mercury(c,q-moon,max(.00001,.025*fade),u*2.8,.88);
  c=lerp(c,ruby,fade*disk(q-oval*vec(3.*u+1.01),.016));
  if(u>1.43){
     float2 d=p-hole;
     float r=lerp(R*zoom,.74,soft(1.72,2.,u));
     float2 j=d*zoom/r;
     float3 cover=deep+.018;
     cover+=white*.45*edge(d,.057,.00075);
     cover=lerp(cover,sphereColor(j,u*3+.47,.5),disk(j,1.));
     c=lerp(c,cover,disk(d,.055)*soft(1.43,1.779,u));
  }
  if(u< -1.70){
     float phase=soft(-2.,-1.735,u);
     float rad=R+1.537*phase;
     float3 shell=deep+.016+white*.33*edge(p-loc,rad+.018,.0014);
     c=lerp(shell,c,disk(p-loc,rad));
  }
  return float4(c,1.);
}
float4 Composite(float4 pos:SV_POSITION):SV_TARGET{return sampleOut(fromScreen(pos));}
