#include "core.hlsli"
// A travelling twist on a closed winding. Multiple strips share the same Frenet frame.
float3 path(float a,float u){
   float phase=u*2.9+.18;
   float g=soft(.44,1.39,u);
   float lobe=3.*a+phase;
   float main=.973+.246*cos(lobe)+.071*cos(7.*a+phase*2.);
   float th=2.*a-.37*u;
   float3 p=float3(main*vec(th)*float2(1.31,.866),(.745+.17*sin(3.*a-4.*u))*sin(lobe));
   float3 q=float3(vec(3*a+phase)*float2(1.12,.86),.54*cos(7*a+1.-u));
   p.z+=.111*sin(5.*a-3.61*u);
   p.yz=rot(p.yz,.56*sin(1.96*u));
   p.xz=rot(p.xz,.704*sin(1.64*u-.4));
   p.xy=rot(p.xy,.41*sin(2.73*u));
   return p;
}
Vertex Mesh(uint idx:SV_VertexID,uint ins:SV_InstanceID){
   float2 uv=vertexUV(idx);
   float u=t-11.;float a=uv.x*TAU;
   float entry=expo(.02,.87,u),finish=soft(2.13,2.975,u);
   float k=float(ins);
   float size=(.01+.99*entry)*(1.-.985*finish);
   float ang=2.*a+.82*sin(3*a-.9)+1.173*u;
   float3 cen=path(a,u),tang=normalize(path(a+.002,u)-path(a-.002,u));
   float3 side=normalize(cross(float3(0,0,1.),tang)), up=cross(tang,side);
   float3 crossdir=cos(ang)*side+sin(ang)*up;
   float3 frontdir=cos(ang)*up-sin(ang)*side;
   float3 p,n;
   float f=.78+.22*cos(3*a-2.49*u);float w=.29*f;
   if(part==0){
      float v=((k+.5)-4.5+(uv.y-.5)*.966)/4.5;
      float groove=.0018*sq(2*uv.y-1.);
      p=cen+crossdir*v*w+frontdir*(.054*sq(v)+groove);
      n=normalize(frontdir-(.108*v/w+.17*(2.*uv.y-1))*crossdir);
   }else{
      float2 cs=vec(uv.y*TAU);
      float d=k<1.5?-1.:1.;
      float v=d*(1.+fmod(k,2.)*.203);
      n=cs.x*crossdir+cs.y*frontdir;
      p=cen+v*w*crossdir+frontdir*.055+n*(.0044+.004*(1.-fmod(k,2.)));
   }
   float expand=1.+.46*pulse(.372,.198,u)+.111*sin(5.083*u)+.31*soft(1.56,2.129,u);
   p*=size*expand;
   p.xy=rot(p.xy,4.*finish-1.24*(1.-entry));
   n.xy=rot(n.xy,4.*finish-1.24*(1.-entry));
   return project(p,n,uv,ins,4.76,4.58);
}
float4 Surface(Vertex i,bool front:SV_IsFrontFace):SV_TARGET{
   float u=t-11.;float3 n=normalize(i.normal),view=normalize(float3(0,0,4.76)-i.world);
   float x=i.uv.x; float3 ref=studio(n,view,1.1*u+.66,.4);
   float edge=saturate(sstep(.12,.0,i.uv.y)+sstep(.89,1.,i.uv.y));
   float3 c=ref*(1.11+.063*sin(i.id+u*2.+x*TAU*21.));
   float arc=frac((x+2.-.34*u)*3.);
   float light=pulse(.48,.063,arc);
   float st=hair(frac(x*192.)-.5,.166);
   if(i.layer==0){
      c+=float3(1.,.99,.97)*(.204*edge+.121*light);
      if(i.id==1.)c=lerp(c,ruby*(.56+.94*ref.r)+.086*edge,.91);
      if(i.id==6.)c*=.96-.34*st;
   }else{
      if(i.id==1.)c=.3+c;
      else if(i.id==3.)c=lerp(.16+c,ruby,.76);
   }
   c=lerp(deep+.011,c,.35+.65*soft(-1.37,.35,i.world.z));
   return float4(c,1);
}
float4 Backdrop(float4 pos:SV_POSITION):SV_TARGET{
    float2 p=coord(pos);float u=t-11.;
    float3 c=deep+.016;
    float mask=soft(0.,.94,u)*(1.-soft(1.98,2.47,u));
    float r=length(p),z=atan2(p.y,p.x);
    float2 co=rot(p,.16*sin(u*3.14));
    float guide=waveguide(co,float2(1.65,.683),.0015)+.68*edge(p,.655+.16*sin(u*3.47),.0012);
    float2 grid=frac(co/.108)-.5;
    float dots=disk(grid,.044);
    c+=mask*(.28*guide+.14*dots)*smoothstep(.4,1.23,r);
    c+=.083*exp(-8.*sq(r-.87))*mask;
    return float4(c,1);
}
float4 Composite(float4 pos:SV_POSITION):SV_TARGET{
   float u=t-11.;float2 p=coord(pos);float3 c=fromScreen(pos);
   float hold=soft(.38,.965,u)*(1.-soft(1.934,2.48,u));
   float lift=expo(.03,.6,u),end=soft(2.05,2.946,u);
   float2 k=p*float2(.69,1.39);
   float fade=1.-.965*exp(-sq(dot(k,k))*5.27)*hold;
   c*=fade;
   float2 signPos=rot(p,.045*sin(u*3.));
   float title=label(signPos,float2(-.015,-.037),.315+.061*hold,TLoop);
   float tag=label(p,float2(-.108,.337),.079,TFig5)+label(p,float2(.071,.337),.067,TRe);
   float2 q=rot(p-.363*float2(0,-1),-u*2.);
   float dotRed=disk(q,.029);
   c=lerp(c,white,hold*saturate(title+tag));
   c=lerp(c,ruby,hold*dotRed);
   float2 orb=vec(PI+u*-3.93)*float2(1.47,.791)*lift*(1-end);
   orb=lerp(orb,float2(.061,-.11)+vec((-5.+u)*2.7)*.053,end);
   float R=.227-.119*lift+.336*end;
   float3 sphere=sphereColor((p-orb)/R,.831+1.9*u+.79537*end,.87);
   sphere=lerp(sphere,sphere*float3(1.,.19,.035)+float3(.38,.028,0),end);
   c=lerp(c,sphere,disk(p-orb,R));
   return sampleOut(c);
}
