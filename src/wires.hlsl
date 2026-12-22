#include "core.hlsli"
float3 strand(float s,float k,float u){
    float drive=soft(.0,.54,u);
    float shrink=soft(1.53,2.17,u);
    float amp=drive*(1.-shrink);
    float x=(s-.5)*5.5;
    float angle=3.94*u+2.25*x+1.4*k+.33*sin(2.7*x+2.*u+2.34*k);
    float spread=1.-.66*pulse(.0,.69,x);
    float r=spread*(1.03-.36*k*k)+.14;
    float2 m=vec(angle)*r;
    m.y+=.55*.7*sin(x*3.68-u*2.1+2.16*k);
    m.x+=.17*sin(u*4.79+x*3.7+.83*k)+.12*k;
    m.x=sign(k)*(.35+.36*(1.-k*k)+.112*sin(x*3.74+u*4.3))*(1.-spread)*1.6+m.x*spread;
    m*=amp;
    float2 q=float2(x,m.x);
    q=rot(q,(.251*sin(4.*u)+.23*(.4-u))*amp);
    return float3(q,m.y);
}
Vertex Mesh(uint id:SV_VertexID,uint ins:SV_InstanceID){
    float2 uv=vertexUV(id);float k=(float(ins)+.5)*2./float(objects)-1.;
    float u=t-6.5;float f=soft(0.,.24,u)*(1.-soft(1.81,2.22,u));
    float s=uv.x;
    float3 p=strand(s,k,u);
    float3 tangent=normalize(strand(s+.001,k,u)-strand(s-.001,k,u));
    float3 up=normalize(cross(float3(0,0,1.),tangent)), side=cross(tangent,up);
    float2 cs=vec(uv.y*TAU);
    float3 norml=up*cs.x+side*cs.y;
    float r=.00173+.00145*hash(float(ins)*4.33)+.00086*sin(7.21*s);
    if(part==1) r=.005+.0024*sin(12.*s+float(ins)*6.);
    float ra=r*f+.00002;
    float3 world=p+norml*ra;
    return project(world,norml,uv,ins,3.95,3.81);
}
float4 Surface(Vertex i):SV_TARGET{
    float z=i.world.z;
    float u=t-6.5;
    float3 n=normalize(i.normal);
    float3 eye=normalize(float3(0,0,3.95)-i.world);
    float3 col=studio(n,eye,u*1.24+1.23,.0);
    col=((.29+.89*col)*(.52+.51*hash(i.id*14.54)));
    col+=pulse(.01,.18,i.world.x-.97*sin(4.1*u+i.id*.034))*.53;
    col=lerp(col,ruby*(.86+.4*col),i.layer==1?1.:0.);
    col=lerp(deep,col,sstep(-2.,.78,z)*.98+.08);
    float env=soft(.0,.20,u)*(1.-soft(1.91,2.21,u));
    return float4(lerp(deep+.021,col,env),1.);
}
float4 Backdrop(float4 pos:SV_POSITION):SV_TARGET{
    float2 p=coord(pos);float u=t-6.5;
    float3 c=deep+.022+.026*exp(-3.*dot(p,p))*pulse(.91,.5,u);
    float hr=1.-soft(0.,.19,u);
    float fade=soft(.14,.68,u)*(1.-soft(1.5,2.04,u));
    float q=length(p*float2(.88,1));
    float z=frac(q*15.-2.2*u);
    c+=.064*fade*hair(z-.5,.014);
    c=lerp(c,ruby,hair(p.y,.003)*hr);
    return float4(c,1.);
}
float4 Composite(float4 pos:SV_POSITION):SV_TARGET{
    float2 p=coord(pos);float u=t-6.5;
    float3 c=fromScreen(pos);
    float intro=soft(.19,.67,u);
    float outp=soft(1.35,2.,u);
    float f=intro*(1.-outp);
    float2 v=p;
    float s=.81+.19*intro+1.25*outp;
    float h=.307*max(.016,1.-outp);
    v.y+=.057*sin(v.x*3.09+u*4.32)*(1.-outp);
    float a=mono(v,float2(0,.00),float2(1.33*s,h),TWave);
    float2 z=p/float2(.8,.53);
    float b=exp(-dot(z,z)*1.59);
    c*=1.-.89*b*f;
    float cn=label(p,float2(.041,.338),.064,TTe)+label(p,float2(-.124,.338),.068,TFig3);
    float ornament=mark(p+float2(0,.367),.049,u*3.55);
    c=lerp(c,white,saturate(cn+a)*f);
    c=lerp(c,ruby,ornament*f);
    float pinch=soft(1.64,2.17,u);
    float strike=acceler(2.346,2.5,u);
    float R=.023+.070*pinch+.051*pulse(2.147,.09,u)-.031*soft(2.182,2.366,u);
    float hold=1.-soft(2.15,2.32,u);
    float residual=hair(p.y,.0031)*(1.-soft(1.55*hold,1.55*hold+.12,abs(p.x)));
    c=lerp(c,ruby,pinch*residual);
    float radial=edge(p,.092+.211*(1.-pinch)+strike*.87,.00098);
    c+=radial*white*pinch*(1.-soft(2.2,2.31,u));
    float rr=max(.00001,R*pinch);
    c=lerp(c,ruby,disk(p,rr));
    c+=float3(.11,.025,.01)*pulse(0.,rr*2.,length(p))*pinch;
    if(u>2.346){
        float th=atan2(p.y,p.x);
        float2 sxy=rot(p,th*.01);
        float d=length(sxy);
        float rays=pow(abs(sin(th*25.+sin(11.*th)+1.22)),12.);
        c=lerp(c,ruby,coverage(d-rr-strike*(.19+rays*.29)));
    }
    return sampleOut(c);
}
