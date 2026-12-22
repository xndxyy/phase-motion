#define Mesh WideMesh
#define Backdrop SourceBG
#define Composite SourceFG
#include "orbit.hlsl"
#undef Mesh
#undef Backdrop
#undef Composite
Vertex Mesh(uint v:SV_VertexID,uint id:SV_InstanceID){
   Vertex o=WideMesh(v,id);
   o.pos.xy=float2(-o.pos.y,o.pos.x*.31640625);
   return o;
}
float4 Backdrop(float4 pos:SV_POSITION):SV_TARGET{
   float u=t-11.;float2 p=coord(pos);float3 c=deep+.016;
   float show=soft(.0,.71,u)*(1.-soft(2.13,2.73,u));
   float dots=disk(frac(p/.063)-.5,.047);
   float guides=waveguide(rot(p,.331*sin(2.31*u)),float2(.451,.793),.00074);
   c+=show*(.22*guides+.12*dots*smoothstep(.28,.641,length(p)));
   return float4(c,1.);
}
float4 Composite(float4 pos:SV_POSITION):SV_TARGET{
   float u=t-11.;float2 p=coord(pos);float3 c=fromScreen(pos);
   float hold=soft(.334,.849,u)*(1.-soft(1.90,2.453,u));
   float lift=expo(.03,.6,u),end=soft(2.05,2.946,u);
   float2 k=p*float2(1.57,2.31);
   c*=1.-.963*exp(-sq(dot(k,k))*2.38)*hold;
   float title=label(rot(p,.04*sin(u*3.)),float2(-.022,-.027),.159+.043*hold,TLoop);
   float tag=label(p,float2(-.071,.197),.053,TFig5)+label(p,float2(.036,.197),.048,TRe);
   c=lerp(c,white,hold*saturate(title+tag));
   c=lerp(c,ruby,disk(p+float2(.012,.209),.02)*hold);
   float2 orb=vec(PI*.5-u*3.93)*float2(.429,.796)*lift*(1.-end);
   orb=lerp(orb,float2(.061,-.11)+vec((u-5.)*2.7)*.053,end);
   float R=.154-.085*lift+.394*end;
   float3 sphere=sphereColor((p-orb)/R,.831+1.9*u+.79537*end,.87);
   sphere=lerp(sphere,sphere*float3(1.,.19,.035)+float3(.38,.028,0),end);
   c=lerp(c,sphere,disk(p-orb,R));
   return sampleOut(c);
}
