#define Backdrop SourceBG
#define Composite SourceFG
#include "liquid.hlsl"
#undef Backdrop
#undef Composite
float letters(float2 p,float u){
    float f=expo(.056,.73,u);
    float2 v=p;
    v.y+=.029*sin(v.x*6.+3.4*u);
    return label(v,float2(-.026,-.006),.303+.23*(1.-f),TDrop)*f;
}
float4 Backdrop(float4 pos:SV_POSITION):SV_TARGET{
   float2 p=coord(pos);float u=t-4.;
   float k=soft(0.,.26,u)*(1.-soft(1.596,2.09,u));
   float angle=1.60*(1.-soft(1.48,2.39,u));
   float2 q=rot(p,-angle)/.604;
   float3 f=field(q,u),g=field(q+.103*ex-.048*ey,u);
   float3 c=stock(p);
   float2 rolled=rot(p,angle*.55+.268*u);
   c=lerp(c,ruby,waveguide(rolled,float2(.92,.239),.0013)*k);
   float2 uv=p+rot(f.yz,angle)*exp(-abs(f.x)*9.)*.062;
   c=lerp(c,deep,letters(uv,u)*k);
   c*=1.-.25*k*sstep(-.26,.12,g.x);
   c+=.105*pulse(-.010,.022,g.x)*k;
   c=lerp(c,deep+.022,soft(1.75,2.32,u));
   float3 n=normalize(float3(rot(f.yz,angle),sqrt(max(.00001,f.x))));
   float3 steel=studio(n,float3(0,0,1),1.38*u+.61,1.);
   float3 r=reflect(float3(0,0,-1),n);
   float2 a=p+.44*r.xy;
   float reflected=letters(float2(a.x,-a.y),u);
   steel*=1.-.71*reflected*k;
   steel=lerp(steel,ruby,pulse(.67,.058,r.y-.28*r.x+.148*sin(5.1*u))*.921);
   c=lerp(c,steel,coverage(-f.x)*soft(.0,.132,u)*(1.-soft(2.009,2.49,u)));
   [loop]for(uint j=0;j<19;j++){
       float s=hash(2.65*j+.91),h=hash(18.+j);
       float an=TAU*s+u*(h-.341)*1.98;
       float2 xy=vec(an)*float2(.488,.748)*(.88+.36*h);
       xy+=.087*vec(4.12*u+2.13*j);
       float radius=max(.00001,(.008+.023*sq(h))*k);
       if(j%5u!=3u)mercury(c,p-xy,radius,u*3.+j,.91);
       else c=lerp(c,ruby,disk(p-xy,radius*.91));
   }
   float tag=label(p,float2(-.114,.251),.058,TFig2)+label(p,float2(.021,.251),.049,TLi);
   float foot=label(p,float2(-.026,-.242),.041,TTo);
   c=lerp(c,black,saturate(tag+foot)*k);
   float vertical=soft(1.88,2.5,u);
   return float4(lerp(c,ruby,vertical*hair(p.x,.00196)),1);
}
float4 Composite(float4 pos:SV_POSITION):SV_TARGET{return sampleOut(fromScreen(pos));}
