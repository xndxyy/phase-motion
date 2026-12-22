#include "core.hlsli"
float yawCam(float u){return .06+.73*expo(.04,.94,u)-.94*soft(.91,1.84,u);}
float3 turn(float3 a,float yaw,float tilt){
  a.xz=rot(a.xz,yaw);a.xy=rot(a.xy,tilt);return a;
}
float3 tiltplate(float3 a,float q,float open,float u){
  a.xy=rot(a.xy,open*(.62*q+.21*sin(q*3.54+u*3.2)));
  a.xz=rot(a.xz,open*.38*sin(q*3.7-u*2.9));
  return a;
}
Vertex Mesh(uint id:SV_VertexID,uint ins:SV_InstanceID){
  float2 uv=vertexUV(id); float u=t-2.,q=(ins+.5)*2./objects-1.;float k=uv.y*2-1;
  float split=soft(.015,.73,u-.044*q);
  float open=(.74*split+.26*soft(.38,1.31,u))*(1.-.13*soft(1.47,2.,u));
  float R=.741+.046*pulse(.147,.11,u)+.018*sin(4*u);float dr=R/objects;
  float x=q*R;float radius=sqrt(max(.0001,R*R-x*x));
  float2 dir=vec(uv.x*TAU);
  float d=dr*lerp(1.009,.55,split);
  float3 p,n;
  if(part==0){
      p=float3(k*d,dir*lerp(sqrt(max(.00001,R*R-sq(x+k*d))),radius,split));
      n=normalize(lerp(float3(x+k*d,p.yz),float3(.12*k,dir),split));
  }else{
      float kside=part==1?1.:-1.;
      float r=lerp(sqrt(max(.00001,R*R-sq(x+kside*d))),radius,split);
      p=float3(kside*d,dir*uv.y*r);
      n=float3(kside,(.022+.015*sin(uv.y*9))*dir*uv.y);
  }
  float yaw=yawCam(u);
  float angle=.314*split-.42*u+.78*soft(.42,1.47,u)+.53*acceler(1.51,2,u);
  float explode=acceler(1.52,2.,u);
  float sx=.80*soft(.04,.72,u)-.82*soft(1.39,2,u);
  float3 trans=float3(x*(1+open*1.04)+q*q*q*(explode*3.1),.143*open*sin(u*4.+q*4.01),.02*cos(PI*q*1.4)*open);
  p=tiltplate(p,q,open,u);n=tiltplate(n,q,open,u);
  p=turn(p+trans,yaw,angle);n=turn(n,yaw,angle);
  p.xy+=float2(sx,.04*sin(u*4.)*open);
  p*=1+explode*1.94;
  return project(p,n,uv,ins,5.6,5.47);
}
float4 Surface(Vertex i,bool front:SV_IsFrontFace):SV_TARGET{
   float u=t-2.; float s=(i.id+.5)/59.,q=2.*s-1.;
   float unfold=soft(.015,.68,u-.044*q);
   float3 n=normalize(i.normal),v=normalize(float3(0,0,5.6)-i.world);
   float3 c=studio(n,v,6.47+u*2.15,.5);
   if(i.layer!=0){
      float r=i.uv.y;float groove=sstep(.961,.994,r);
      float f=.42+.23*cos(6.83*q+u*3.1)+.24*sin(12.23*i.uv.x+u*3.7);
      float ao=.11+.85*sstep(.39,1.,r);
      float brush=noise(float2(433*r,q*2))-.5;
      c=lerp(c,lerp(c,halfgrey*(f+groove),.33)*ao+brush*.036,unfold);
      c+=.46*pulse(.994,.006,r);
      c*=1.-.37*pulse(.978,.003,r);
      if(i.id==31)c=lerp(c,ruby*(.7+c.r*.45),unfold);
   }else{
      float3 r=studio(n,v,7.29+u*2.,.06);
      c=lerp(c,.2+.87*r,unfold);
      if(i.id==31)c=lerp(c,ruby,unfold);
   }
   return float4(c,1.);
}
float4 Backdrop(float4 pos:SV_POSITION):SV_TARGET{
   float u=t-2.;float2 p=coord(pos);
   float2 d=p-float2(.635*soft(0.,.77,u),0);
   float3 c=deep+.013+.034*exp(-dot(d,d)*1.6);
   float a=atan2(d.y,d.x)+.72*u;
   float guides=.21*edge(d,.875+.069*sin(u*3.),.001)+.18*edge(d,1.33,.001);
   float motif=hair(frac(a*59./TAU)-.5,.036)*sstep(.039,0.,abs(length(d)-.962));
   c+=float3(.84,.84,.88)*(guides+.52*motif)*soft(.12,.64,u);
   float2 lens=rot(d,.42-.61*u);
   c=lerp(c,ruby,waveguide(lens,float2(1.49,.44),.0013)*soft(.19,.82,u));
   float tag=soft(.10,.52,u)*(1.-soft(1.43,1.89,u));
   float2 xy=p+.22*ex*(1-tag);
   c=lerp(c,white,tag*label(xy,float2(-1.029,.038),.443,TSolid));
   return float4(c,1);
}
float4 Composite(float4 pos:SV_POSITION):SV_TARGET{
   float3 c=fromScreen(pos);float2 p=coord(pos);float u=t-2.;
   float tag=soft(.17,.57,u)*(1.-soft(1.38,1.82,u));
   float2 q=p+.09*ex*(1.-tag);
   float plate=leftLabel(q,float2(-1.59,.414),.083,TFig1)+leftLabel(q,float2(-1.434,.412),.069,TSt);
   float track=rule(q,float2(-1.59,-.36),float2(-1.59+tag*.792,-.36),.001);
   float2 k=q-float2(-1.56+.73*norm(u,.2,1.72),-.36);
   c=lerp(c,white,saturate(plate+track)*tag);
   c=lerp(c,ruby,disk(k,.026)*tag);
   float2 z=rot(p-.036*ey,-.34);
   float enter=soft(1.76,1.999,u);
   c=lerp(c,stock(p),coverage(1.63-z.y-enter*3.26));
   return sampleOut(c);
}
