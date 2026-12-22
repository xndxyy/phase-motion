#include "core.hlsli"
float4 Flat(uint id:SV_VertexID):SV_POSITION{
    return float4(id==2?3.:-1.,id==1?3.:-1.,.9999,1.);
}
float4 Output(float4 pos:SV_POSITION):SV_TARGET{
   float2 uv=pos.xy/float2(W,H);
   float3 c=fromScreen(pos);float m=log2(max(1.,H/720.));
   float3 b=screenTex.SampleLevel(AA,uv,1.6+m).rgb;
   float3 g=screenTex.SampleLevel(AA,uv,3.55+m).rgb;
   float3 gl=screenTex.SampleLevel(AA,uv,5.7+m).rgb;
   c=lerp(c,b,.035); c+=.065*max(0,g-.55)+.068*max(0,gl-.60);
   c+=min(c,.35)*.018*gl;
   float3 over=max(0.,c-.85);c=min(c,.85)+.153*over/(over+.15);
   float grain=(hash2(pos.xy+frac(frame_id*.41)*432.)+hash2(pos.yx+3.271)-1.);
   c+=(.011+.011*saturate(1.-2.*abs(c.g-.5)))*grain;
   return float4(saturate(c),1);
}
