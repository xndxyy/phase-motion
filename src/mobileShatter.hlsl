#define Mesh WideMesh
#define Backdrop SourceBG
#define Composite SourceFG
#include "shatter.hlsl"
#undef Mesh
#undef Backdrop
#undef Composite
Vertex Mesh(uint vert:SV_VertexID,uint ins:SV_InstanceID){
   Vertex o=WideMesh(vert,ins);
   o.pos.xy=float2(-o.pos.y,o.pos.x*.31640625);
   return o;
}
float4 Backdrop(float4 pos:SV_POSITION):SV_TARGET{
   float u=t-9.;float2 p=coord(pos);float a=atan2(p.y,p.x);
   float rise=expo(.0,.39,u);
   float depart=soft(1.158,1.781,u);
   float final=soft(1.57,2.,u);
   float card=noise(p*17.2)+.43*noise(134*p);
   float3 c=float3(1.021,.132,.045)+float3(.072,.048,.027)*(card-.71);
   float2 q=rot(p,.117*sin(6*u)*exp(-u*3)-.46*depart)+float2(.025,.022);
   float z=dot(q,float2(-.49,1.));
   float off=lerp(.087,.028,rise)+depart*.56;
   q.x-=sign(z)*off;
   q.x+=.48*sq(depart)*q.y;
   float2 size=float2(.773,.866)*(.37+.64*rise+.056*u+.53*depart);
   float type=mono(q,0.,size,TCut)*sstep(.005,.0085,abs(z));
   c=lerp(c,deep+.018*card,type*(1.-soft(1.33,1.82,u)));
   float g=waveguide(rot(p,-u*.84),float2(.36,.881),.00068);
   c=lerp(c,black,g*.72*(1.-depart));
   float rays=pow(abs(sin(38.*a+1.2*sin(a*13.35))),7.);
   c=lerp(c,deep,.67*exp(-u*5.)*rays);
   return float4(lerp(c,deep+.012,final),1.);
}
float4 Composite(float4 pos:SV_POSITION):SV_TARGET{
   float2 p=coord(pos);float3 c=fromScreen(pos);float u=t-9.;
   float f=soft(.13,.36,u)*(1.-soft(1.09,1.45,u));
   float tag=label(p,float2(-.115,.583),.062,TFig4)+label(p,float2(.053,.583),.056,TRi);
   c=lerp(c,white,f*saturate(tag+mark(p+float2(.02,.621),.058,1.94*u)));
   float end=soft(1.36,2.,u);
   float R=max(.000001,.154*end);
   c=lerp(c,sphereColor(p/R,.831+1.9*(u-2.),.87),disk(p,R)*end);
   return sampleOut(c);
}
