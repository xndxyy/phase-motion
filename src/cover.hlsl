#define Backdrop RingBG
#define Composite RingFG
#define Mesh RingMesh
#include "orbit.hlsl"
#undef Backdrop
#undef Composite
#undef Mesh
#define Backdrop StampBG
#define Composite StampFG
#include "title.hlsl"
#undef Backdrop
#undef Composite
Vertex Mesh(uint v:SV_VertexID,uint id:SV_InstanceID){
   Vertex o=RingMesh(v,id);
   if(W<H)o.pos.xy=float2(-o.pos.y,o.pos.x*.31640625);
   return o;
}
float4 Backdrop(float4 pos:SV_POSITION):SV_TARGET{
   float2 p=coord(pos);
   float3 c=deep+.017;
   float2 q=W<H?rot(p,1.57)/.5625:p;
   float m=waveguide(rot(q,.353),float2(1.607,.659),.0014);
   float b=edge(q,1.207,.0011);
   c+=.049*exp(-sq(length(q)-.831)*4.);
   c=lerp(c,white,.335*b);
   c=lerp(c,ruby,m);
   return float4(c,1);
}
float4 Composite(float4 pos:SV_POSITION):SV_TARGET{
   float2 p=coord(pos);float3 c=fromScreen(pos);
   bool mobile=W<H;
   float2 s=mobile?float2(.271,.335):float2(.68,.51);
   float2 k=mobile?float2(.434,.24):float2(1.087,.356);
   float2 q=p+ey*.031;
   float center=exp(-sq(sq(q.y/k.y)+pow(abs(q.x/k.x),4.))*.62);
   c=lerp(c,deep,.947*center);
   float printMask=saturate(.5-brand(q/s,.05)/.004);
   float labelY=mobile?.203:.385;
   float labelH=mobile?.068:.113;
   float plate=label(p,float2(0.,labelY),labelH,TPxs);
   float desc=label(p,float2(0.,-labelY-.033),mobile?.036:.067,TSmall);
   c=lerp(c,white,saturate(printMask+plate+desc));
   float2 bri=mobile?float2(.327,-.416):float2(.998,-.544);
   if(mobile)bri=float2(.252,-.454);
   float R=mobile?.107:.195;
   float2 dc=(p-bri)/R;
   float3 red=sphereColor(dc,.162,.13)*float3(1.,.179,.041)+float3(.315,.013,0.);
   c=lerp(c,red,disk(dc,1.));
   float2 sat=mobile?float2(-.282,.528):float2(-1.147,.31);
   mercury(c,p-sat,mobile?.049:.073,1.201,.83);
   return sampleOut(c);
}
