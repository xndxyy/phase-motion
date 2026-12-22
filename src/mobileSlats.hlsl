#define Mesh MeshSource
#define Backdrop SourceBG
#define Composite SourceFG
#include "slats.hlsl"
#undef Mesh
#undef Backdrop
#undef Composite
Vertex Mesh(uint id:SV_VertexID,uint ins:SV_InstanceID){
    Vertex o=MeshSource(id,ins);
    float u=t-2.;
    float f=soft(.0,.75,u);
    float2 offset=float2(.80*soft(.04,.72,u)-.82*soft(1.39,2,u),0.);
    offset*=1.+acceler(1.52,2.,u)*1.94;
    float2 coordnew=(o.pos.xy*float2(W/H,1)-5.47*offset);
    float a=f*1.206;
    float scale=1.-.352*f;
    o.pos.xy=(rot(coordnew,a)*scale+float2(-.015,.218)*f*o.pos.w)*float2(H/W,1.);
    o.normal.xy=rot(o.normal.xy,a);
    return o;
}
float4 Backdrop(float4 pos:SV_POSITION):SV_TARGET{
   float2 p=coord(pos);float u=t-2.;float f=soft(.05,.4,u);
   float2 q=rot(p-ey*.188,.19-.64*u);
   float3 c=deep+.018+.038*f*exp(-3.*dot(q,q));
   c+=.26*f*edge(q,.501,.0005);
   c=lerp(c,ruby,waveguide(q,float2(.371,.844),.0009)*f);
   return float4(c,1);
}
float4 Composite(float4 pos:SV_POSITION):SV_TARGET{
   float2 p=coord(pos);float u=t-2.;
   float3 c=fromScreen(pos);
   float tag=soft(.184,.59,u)*(1.-soft(1.36,1.818,u));
   float2 q=p+(.069*(1.-tag))*ey;
   float title=label(q,float2(-.052,-.519),.281,TSolid);
   float meta=label(q,float2(-.105,-.266),.053,TFig1)+label(q,float2(.01,-.266),.045,TSt);
   float line1=rule(q,float2(-.405,-.749),float2(.319,-.749),.00091);
   c*=1.-.83*tag*exp(-10.*sq(q.y+.461));
   c=lerp(c,white,saturate(title+meta+line1)*tag);
   c=lerp(c,ruby,disk(q-float2(-.409+.731*norm(u,.25,1.54),-.749),.017)*tag);
   c=lerp(c,stock(p),coverage(1.172-rot(p,-.51).y-soft(1.76,1.999,u)*2.344));
   return sampleOut(c);
}
