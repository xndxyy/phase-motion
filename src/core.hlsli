#ifndef PHASE_COMMON_HLSL
#define PHASE_COMMON_HLSL
#include "../work/type.inc"
cbuffer Clock : register(b0) {
    float W,H,t,px;
    float2 jitter; float invs,frame_id;
    uint columns,rows,objects,part;
}
Texture2D<float> glyph:register(t0);
Texture2D<float4> screenTex:register(t1);
SamplerState AA:register(s0);
static const float PI=3.14159265359, TAU=6.283185307;
static const float3 black=float3(.041,.042,.047), deep=float3(.016,.018,.023), white=float3(.952,.944,.913);
static const float3 ruby=float3(.982,.121,.048), inkred=float3(.89,.087,.027);
static const float3 halfgrey=float3(.52,.522,.537);
static const float2 ey=float2(0,1),ex=float2(1,0);
float sq(float a){return a*a;}
float2 rot(float2 p,float a){float s,c;sincos(a,s,c);return float2(c*p.x-s*p.y,s*p.x+c*p.y);}
float2 vec(float a){return float2(cos(a),sin(a));}
float2 perp(float2 p){return float2(-p.y,p.x);}
float hash(float x){float3 p=frac(x*float3(.1031,.11369,.13787));p+=dot(p,p.yzx+19.19);return frac((p.x+p.y)*p.z);}
float hash2(float2 x){float3 p=frac(x.xyx*float3(.1031,.103,.0973));p+=dot(p,p.yzx+33.33);return frac((p.x+p.y)*p.z);}
float noise(float2 p){float2 i=floor(p),f=frac(p);f=f*f*(3-2*f);return lerp(lerp(hash2(i),hash2(i+ex),f.x),lerp(hash2(i+ey),hash2(i+1),f.x),f.y);}
float norm(float x,float a,float b){return saturate((x-a)/(b-a));}
float ease(float x){x=saturate(x);return x*x*(3.-2.*x);}
float sstep(float a,float b,float x){return ease(norm(x,a,b));}
float soft(float a,float b,float x){float r=norm(x,a,b);return r*r*r*(r*(6*r-15)+10);}
float expo(float a,float b,float x){float r=norm(x,a,b);return (1-exp2(-8*r))/.99609375;}
float acceler(float a,float b,float x){float r=norm(x,a,b);return r*r*r;}
float pulse(float center,float spread,float x){return exp(-sq((x-center)/spread));}
float2 coord(float4 pos){return (pos.xy+jitter-.5*float2(W,H))*float2(px,-px);}
float coverage(float d){return saturate(.5-d/max(.0000001,.82*length(float2(ddx(d),ddy(d)))));}
float box(float2 p,float2 b){float2 d=abs(p)-b;return length(max(0,d))+min(max(d.x,d.y),0);}
float lineD(float2 p,float2 a,float2 b){float2 d=b-a;return length(p-a-d*saturate(dot(p-a,d)/max(1e-9,dot(d,d))));}
float hair(float d,float r){return saturate(.5+(r-abs(d))/max(.000001,.8*length(float2(ddx(d),ddy(d)))));}
float rule(float2 p,float2 a,float2 b,float r){return coverage(lineD(p,a,b)-r);}
float disk(float2 p,float r){return coverage(length(p)-r);}
float edge(float2 p,float r,float stroke){return hair(length(p)-r,stroke);}
float waveguide(float2 p,float2 size,float thick){return hair((length(p/size)-1)*size.y,thick);}
float mono(float2 p,float2 c,float2 sz,float4 rect){
   float2 u=(p-c)*float2(1,-1)/sz+.5;
   float2 pos=(rect.xy+u*rect.zw)/4096.;
   float2 a=ddx(pos),b=ddy(pos);
   if(any(abs(u-.5)>.505))return 0;
   return glyph.SampleGrad(AA,pos,a,b);
}
float2 sizeOf(float h,float4 rect){return float2(rect.z/rect.w,1)*h;}
float label(float2 p,float2 c,float h,float4 rect){return mono(p,c,sizeOf(h,rect),rect);}
float leftLabel(float2 p,float2 c,float h,float4 rect){float2 s=sizeOf(h,rect);return mono(p,c+.5*s.x*ex,s,rect);}
float rightLabel(float2 p,float2 c,float h,float4 rect){float2 s=sizeOf(h,rect);return mono(p,c-.5*s.x*ex,s,rect);}
float3 stock(float2 p){
    float low=noise(p*12)+noise(p*49)*.4+noise(p*242)*.3;
    return white+float3(.007,.009,.014)+.012*(low-.97)-.014*dot(p,p)*.38+.008*p.y;
}
float mark(float2 p,float size,float a){
    p=rot(p/size,a);
    float k=7;float ang=atan2(p.y,p.x);float z=TAU/k;
    float2 q=rot(p,-z*round(ang/z));
    return coverage(length(float2((q.x-.57)*.416,q.y-.21*(q.x-.5)))-.177);
}
float3 studio(float3 n,float3 V,float spin,float red){
    // A cyclorama with a dark cutter, broad softbox, two strip lights and a bounce card.
    n=faceforward(normalize(n),-V,n);float nv=saturate(dot(n,V));
    float3 r=reflect(-V,n);r.xy=rot(r.xy,.28*sin(.9*spin)-.33);r.xz=rot(r.xz,.42*sin(spin+.63));
    r.yz=rot(r.yz,.25+.19*sin(.76*spin));float2 a=r.xy;
    float u=r.y+.10*sin(3*r.x+spin)+.09*r.z;
    float f=.034+.16*sq(saturate(-u))+.14*saturate(r.x)*saturate(-u);
    f+=.79*sstep(-.02,.045,u)*sstep(.85,.11,u);
    f+=.17*pulse(.63,.38,u);
    f+=.68*pulse(.575,.075,u)*sstep(.65,-.1,r.x);
    f+=.55*pulse(-.47,.135,u)*sstep(-.2,.84,r.x);
    f+=.51*pulse(-.73,.062,u);
    float h=r.x*.86-r.z*.47+.31*r.y;
    f*=1-.91*sstep(-.45,-.385,h)*sstep(.15,.14,h)*sstep(-.1,.3,u);
    f+=1.04*pulse(-.58,.056,h)*sstep(-.45,.1,u);
    f+=.46*pulse(.20,.012,h)*sstep(.25,.86,u);
    f+=.59*pulse(-.23,.007,u)*(.3+.7*abs(r.x));
    float rim=pow(1.-nv,3);
    f=lerp(f,.035,sstep(.26,.095,nv));f+=.86*sstep(.098,.017,nv);
    float3 col=f*lerp(float3(.91,.949,1.03),float3(1,.995,.982),saturate(f))+.016;
    float k=pulse(-.305,.04,u)+pulse(-.36,.011,u);
    float stripe=red*saturate(k)*sstep(.77,-.15,h);
    col=lerp(col,float3(.985,.132,.048),stripe);
    col+=float3(.093,.027,.009)*rim*red;
    return col;
}
float3 sphereColor(float2 uv,float spin,float red){
    float3 n=float3(uv,sqrt(saturate(1.-dot(uv,uv))));
    return studio(n,float3(0,0,1),spin,red);
}
void mercury(inout float3 col,float2 p,float radius,float spin,float red){
    float m=disk(p,radius);
    if(m>0)col=lerp(col,sphereColor(p/radius,spin,red),m);
}
struct Vertex {
  float4 pos:SV_POSITION;
  float3 world:TEXCOORD0;
  float3 normal:TEXCOORD1;
  float2 uv:TEXCOORD2;
  nointerpolation float id:TEXCOORD3;
  nointerpolation uint layer:TEXCOORD4;
};
float2 vertexUV(uint id){return float2(id%(columns+1),id/(columns+1))/float2(columns,rows);}
Vertex project(float3 p,float3 n,float2 uv,uint id,float D,float f){
   Vertex o;float z=D-p.z;float2 xy=f*p.xy+jitter*px*float2(-1,1)*z;
   o.pos=float4(xy.x*H/W,xy.y,(z-.05)*1.00025,z);
   o.uv=uv;o.world=p;o.id=id;o.layer=part;o.normal=n;return o;
}
float3 fromScreen(float4 pos){return screenTex.Load(int3(int2(pos.xy),0)).rgb;}
float4 sampleOut(float3 c){return float4(min(1.65,max(0,c)),1)*invs;}
#endif
