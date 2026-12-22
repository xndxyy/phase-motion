#include "core.hlsli"
// Orthographic section through a smooth union of sphere potentials.
// The gradient of the implicit upper shell supplies the specular surface normal.
float3 mergeDrops(float3 a,float3 b,float s){
   float k=saturate(.5+.5*(b.x-a.x)/s);
   float3 v=lerp(a,b,k);v.x+=s*k*(1-k);return v;
}
float3 drop(float2 p,float r){return float3(r*r-dot(p,p),p);}
float3 field(float2 x,float time){
   float u=time;
   float spin=-.26+.57*sin(3.8*u-1.18);
   float close=soft(1.43,2.14,u);
   float launch=expo(-.03,.76,u);float span=.24+.92*launch-.91*close+.417*pulse(.94,.55,u);
   float2 p=rot(x,-spin);float stretch=lerp(3.5,1.,launch)+close*close*4.;
   p.x/=stretch;
   float r=.517-.264*(1.-launch);
   float3 b=drop(p-float2(-span,.28*sin(3.61*u-.76)),r+.161*sin(3.*u-.12));
   float3 a=drop(p-float2(span,-.33*sin(3.89*u-.47)),r+.125*cos(5.61*u+.36));
   float3 f=mergeDrops(a,b,.31);
   [unroll]for(int j=0;j<8;j++){
      float fi=float(j);
      float s=j<4?-1.:1.;
      float k=fi-4.*floor(fi/4.);
      float z=u*(3.+s*.7)+k*1.62+.4;
      float radius=.177+.096*cos(k*1.27+.11*u*3.);
      float2 o=float2(.55*cos(z),.511*sin(z*1.4));
      float2 v=float2(s*span,-s*.30*sin(3.83*u-.59))+(1.-close)*o;
      f=mergeDrops(f,drop(p-v,radius*launch),.17*launch+.018);
   }
   f.y/=stretch;
   f.yz=rot(f.yz,spin);
   return f;
}
float typography(float2 p,float u){
   float entry=expo(.04,.61,u);
   float scale=.89+.10*u+.6*(1.-entry)+.09*sin(u*3.54);
   float2 q=p/scale;
   q.y+=.047*sin(3.7*q.x+3.51*u)+.183*(1.-entry);
   return label(q,float2(-.03,-.064),.67,TDrop)*entry;
}
float4 Backdrop(float4 pos:SV_POSITION):SV_TARGET{
   float2 p=coord(pos);float u=t-4.;
   float show=soft(0.,.31,u)*(1.-soft(1.69,2.08,u));
   float exit=soft(1.75,2.32,u);
   float2 x=rot(p,.375-.34*sin(2.9*u));
   float2 q=p;
   float3 c=stock(p);
   float arm=rule(p,float2(-1.55,.667),float2(1.55,.667),.00084)+rule(p,float2(-1.55,-.667),float2(1.55,-.667),.00084);
   float motif=waveguide(rot(p,.274+.31*cos(u*3.46)),float2(1.982,.34),.0017);
   c=lerp(c,black,arm*.41*show);
   c=lerp(c,ruby,motif*show);
   float3 b=field(q,u);
   float3 g=field(q+float2(-.027,.085),u);
   float2 npos=p;
   float rip=exp(-abs(b.x)*9.);
   npos+=b.yz*rip*.135;
   float ink=typography(npos,u);
   c=lerp(c,deep,ink*show);
   c*=1.-.33*show*sstep(-.18,.12,g.x);
   c+=.13*pulse(-.017,.018,g.x)*show;
   c=lerp(c,deep+.022,exit);
   float val=coverage(-b.x);
   float3 N=normalize(float3(b.yz,sqrt(max(.00001,b.x))));
   float k=1.06*u+.9;
   float3 steel=studio(N,float3(0,0,1),k,1.);
   float3 ray=reflect(float3(0,0,-1),N);
   float2 reflection=p+.63*ray.xy;
   float reflected=typography(float2(reflection.x,-reflection.y),u);
   steel*=1.-.63*reflected*show;
   steel=lerp(steel,float3(.997,.116,.039),pulse(.66,.049,ray.y-.31*ray.x+.13*sin(5*u))*.9);
   steel+=.13*pow(1.-abs(N.z),2.);
   float depart=soft(2.014,2.49,u);
   c=lerp(c,steel,val*soft(-.01,.13,u)*(1.-depart));
   [loop]for(uint j=0;j<24;j++){
      float s=hash(5.+float(j)*2.61);float h=hash(21.+j);
      float an=TAU*s+u*(h-.37)*1.75;
      float2 xy=vec(an)*float2(1.356,.723)*(.87+.31*h);
      xy.x+=.24*cos(u*4.7+TAU*h);xy.y+=.153*sin(3.91*u+s);
      xy.x+=sign(xy.x)*.682*pulse(.76,.19,abs(xy.y))*sstep(.6,.0,abs(xy.x));
      float radius=(.009+.046*pow(h,3.))*max(.0001,show)*(.01+.99*sstep(.265,.51,abs(xy.x)));
      float2 m=p-xy;
      c*=1.-.18*disk(m+float2(-.21,.37)*radius,radius*.97)*(1-val);
      if(j%7u!=4u)mercury(c,m,radius,k+float(j)*.61,.71);
      else c=lerp(c,ruby,disk(m,radius*.87));
   }
   float rotLine=soft(1.87,2.5,u);
   float height=p.y-.04*(1-rotLine)*sin(9*p.x+7*u);
   c=lerp(c,ruby,rotLine*hair(height,.003));
   return float4(c,1.);
}
float4 Composite(float4 pos:SV_POSITION):SV_TARGET{
   float2 p=coord(pos);float3 c=fromScreen(pos);float u=t-4.;
   float tags=saturate(soft(.12,.57,u)*(1.-soft(1.32,1.84,u)));
   float name=label(p,float2(-.09,.794),.084,TFig2)+label(p,float2(.086,.794),.069,TLi);
   float foot=label(p,float2(.0,-.796),.08,TTo);
   c=lerp(c,black,saturate(name+foot)*tags);
   return sampleOut(c);
}
