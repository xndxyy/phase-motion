#include "core.hlsli"
float3 rotateShard(float3 v,float ang,float ang2,float roll){
   v.xz=rot(v.xz,ang);v.yz=rot(v.yz,ang2);v.xy=rot(v.xy,roll);
   return v;
}
Vertex Mesh(uint vert:SV_VertexID,uint ins:SV_InstanceID){
  float2 uv=vertexUV(vert);float2 p=uv*2.-1.;
  float u=t-9.;
  float id=ins+part*445.+.726;
  float a=hash(id+.6),b=hash(id*4.+.27),g=hash(id*.72),d=hash(id*6.14+3.);
  float th=float(ins)*2.39996323+.2*(a-.5);
  float e=expo(.0,.66+.38*g,u);
  float close=soft(1.173,2.026,u-.081*a);
  float spin=.28*u+.825*u*u+close*2.;
  float turn=th+spin*(.46+.81*g);
  float spread=(.097+e*(.71+1.32*a)+u*.186*g)*(1.-.65*close);
  float3 center=float3(vec(turn)*float2(1.21,.808)*spread,(b-.46)*3.56*e);
  float dist=length(center.xy);
  float scale=lerp(.08,.93,e)*(1-.79*close);
  float X=(.13+.383*sq(d))*(1.21+.93*pulse(.14,.14,u))+.07*g;
  float Y=.09*(.12+b)*(.14+g);
  float tilt=th*.74+u*(3.1+5.07*a);
  float pitch=a*3.4+u*(-2.-b*4.11);
  if(part==1){
     X=.015+.105*b;Y=.006+.033*g;
     center.xy+=e*vec(th-.78)*.31;
  }
  float angle=turn+1.18*close+1.29*soft(.07,.97,u)*(.312+.79*b)+.52*(g-.5);
  float folded=.32*abs(p.y)+.26*sin(p.x*2.+5.*a+u);
  float profile=.035+.964*(1-abs(p.x))*(.86+.14*p.x);
  float3 loc=float3(p.x*X,p.y*Y*profile,Y*folded*profile);
  float3 facet=float3(-.077*cos(p.x*2.+u),-.33*sign(p.y),1.);
  center.xy*=1.+.45*acceler(1.73,2.,u);
  center.z+=2.3*sq(b)*acceler(1.54,2.,u);
  float3 world=center+scale*rotateShard(loc,tilt*.43,pitch,angle);
  float3 n=rotateShard(facet,tilt*.43,pitch,angle);
  return project(world,n,uv,ins,4.83,4.64);
}
float4 Surface(Vertex i,bool front:SV_IsFrontFace):SV_TARGET{
   float3 n=normalize(i.normal);float3 eye=normalize(float3(0,0,4.83)-i.world);float2 uv=i.uv;
   float b=hash(i.id*.628+3.);
   float3 col=studio(n,eye,t-7.,.24);
   float d=1.-abs(uv.y*2-1);
   col=lerp(col,white*.92,sstep(.133,.0,d)*.93);
   float h=.02+.43*abs(uv.x-.41)+.84*pulse(.15,.011,uv.x);
   if(b<.32)col=deep+col*.1+h*.052;
   else if(b<.53)col*=float3(.978,.17,.067);
   else if(b>.92)col=.47*col+.753*white;
   col*=1.-.24*step(uv.y,.49);
   col+=.12*pulse(.5,.052,uv.y);
   float film=soft(1.758,2.,t-9);
   return float4(lerp(col,deep,film),1);
}
float4 Backdrop(float4 pos:SV_POSITION):SV_TARGET{
   float u=t-9;float2 p=coord(pos);
   float r=length(p);float a=atan2(p.y,p.x);
   float rise=expo(0.,.39,u);
   float depart=soft(1.16,1.76,u);
   float final=soft(1.59,2.,u);
   float card=noise(p*11.33)+.43*noise(107*p);
   float3 red=float3(1.021,.132,.045)+float3(.086,.048,.027)*(card-.71);
   red-=float3(.036,.024,.015)*(r-.77);
   float3 c=red;
   float2 q=rot(p,.087*sin(6.1*u)*exp(-3.*u)-.42*depart);
   q.y-=.07*depart;
   float z=dot(q,float2(-.28,1.));
   float sh=lerp(.12,.046,rise)+depart*.823;
   q.x-=sign(z)*sh;
   q.x+=.48*sq(depart)*q.y;
   float2 sz=float2(1.82,1.004)*(.37+.64*rise+u*.058+.5*depart);
   float print1=mono(q,0.,sz,TCut);
   float cut=sstep(.005,.011,abs(z));
   float3 col=deep+float3(.016,.016,.018)*card;
   c=lerp(c,col,print1*cut*(1.-soft(1.35,1.83,u)));
   float2 ring=rot(p,u*.73);
   float tear=waveguide(ring,float2(1.53,.697),.0012);
   float arc=hair(r-.80-.29*rise-.086*u,.0017);
   c=lerp(c,black,min(1.,tear+arc)*.66*(1.-depart));
   float full=soft(0.,.099,u);
   float blaze=pow(abs(sin(a*38.+1.2*sin(a*13.35))),7.);
   float spike=exp(-5.*u)*blaze;
   c=lerp(c,deep,.63*spike);
   c=lerp(c,deep+.012,final);
   return float4(c,1.);
}
float4 Composite(float4 pos:SV_POSITION):SV_TARGET{
   float2 p=coord(pos);float3 c=fromScreen(pos);float u=t-9.;
   float f=soft(.13,.36,u)*(1.-soft(1.09,1.45,u));
   float tag=label(p,float2(-.115,.782),.075,TFig4)+label(p,float2(.083,.782),.071,TRi);
   float logo=mark(p+float2(.0,.781),.076,.297+1.94*u);
   c=lerp(c,white,f*saturate(tag+logo));
   float end=soft(1.36,2.,u);
   float2 m=rot(p,-.3-1.46*(1.-end));
   float iris=coverage((length(p)+.017*sin(atan2(p.y,p.x)*16.)*(1.-end))-.227*end);
   float3 orb=sphereColor(p/max(.001,.227*end),.831+1.9*(u-2.),.87);
   c=lerp(c,orb,iris*end);
   return sampleOut(c);
}
