#define Mesh WideMesh
#define Backdrop SourceBG
#define Composite SourceFG
#include "wires.hlsl"
#undef Backdrop
#undef Mesh
#undef Composite
Vertex Mesh(uint v:SV_VertexID,uint id:SV_InstanceID){
   Vertex o=WideMesh(v,id);
   o.pos.xy=float2(-o.pos.y,o.pos.x*.31640625);
   return o;
}
float4 Backdrop(float4 pos:SV_POSITION):SV_TARGET{
    float2 p=coord(pos);float u=t-6.5;
    float3 c=deep+.022+.026*exp(-4.*dot(p,p))*pulse(.91,.51,u);
    float a=frac(length(p)*26.-u*2.2);
    c+=.047*hair(a-.5,.029)*soft(.16,.7,u)*(1.-soft(1.46,1.94,u));
    return float4(lerp(c,ruby,(1.-soft(.0,.19,u))*hair(p.x,.00196)),1);
}
float4 Composite(float4 pos:SV_POSITION):SV_TARGET{
   float u=t-6.5;float2 p=coord(pos);float3 c=fromScreen(pos);
   float f=soft(.19,.64,u)*(1.-soft(1.35,2.,u));
   float collapse=1.-soft(1.38,1.97,u);
   float2 q=p;
   q.y+=.031*sin(5.*q.x+4.32*u)+.035;
   q.x+=.027;
   float type=mono(q,0.,float2(.773*max(.013,collapse),.193),TWave);
   float tag=label(p,float2(-.123,.169),.046,TFig3)+label(p,float2(.029,.169),.05,TTe);
   c*=1.-.929*exp(-sq(p.y*3.08))*f;
   c=lerp(c,white,saturate(type+tag)*f);
   c=lerp(c,ruby,f*mark(p+float2(.018,.231),.038,3.55*u));
   float pinch=soft(1.64,2.17,u);
   float d=1.-soft(2.15,2.32,u);
   float r=.016+.046*pinch+.037*pulse(2.147,.09,u)-.017*soft(2.182,2.366,u);
   c=lerp(c,ruby,hair(p.x,.0021)*(1.-soft(.77*d,.77*d+.052,abs(p.y)))*pinch);
   c+=edge(p,.070+.157*(1.-pinch),.00075)*pinch*(1.-soft(2.2,2.31,u));
   float a=atan2(p.y,p.x);
   float spikes=pow(abs(sin(a*25.+sin(11.*a)+1.22)),12.);
   c=lerp(c,ruby,disk(p,r*pinch+acceler(2.346,2.5,u)*(.09+spikes*.21)));
   return sampleOut(c);
}
