#define NOMINMAX
#include <windows.h>
#include <dxgi1_2.h>
#include <d3d11.h>
#include <d3dcompiler.h>
#include <wrl/client.h>
#include <cstdio>
#include <io.h>
#include <fcntl.h>
#include <numeric>
#include <cmath>
#include <string>
#include <vector>
#include <fstream>
#include <iostream>
#include <map>
#include <algorithm>
#include <stdexcept>
using namespace std;
using Microsoft::WRL::ComPtr;
template<typename T> using Ptr=ComPtr<T>;
#define DX(x) do{HRESULT result=(x); if(FAILED(result)){fprintf(stderr,"D3D 0x%08lX at %s:%d\n",result,__FILE__,__LINE__);throw runtime_error(#x);}}while(false)
using VS=Ptr<ID3D11VertexShader>;
using PS=Ptr<ID3D11PixelShader>;
using Buffer=Ptr<ID3D11Buffer>;
using Tex=Ptr<ID3D11Texture2D>;
using SRV=Ptr<ID3D11ShaderResourceView>;
using RTV=Ptr<ID3D11RenderTargetView>;
Ptr<ID3D11Device> device;
Ptr<ID3D11DeviceContext> ctx;
struct Constants {
   float width, height, time, px;
   float jx, jy, invsamples, frameno;
   unsigned nx, ny, objects, part;
} params;
struct Pass{ unsigned x,y,count; };
struct Shot{ double at; string name; vector<Pass> meshes; };
struct Draw{ VS vs; PS bg,ink,combine; };
struct Layer { Tex tex; SRV srv; RTV rtv; };
int W,H;
Ptr<ID3DBlob> compile(string name,const char* entry,const char* target){
    Ptr<ID3DBlob> obj,msg;
    string path="src/"+name+".hlsl"; wstring w(path.begin(),path.end());
    HRESULT hr=D3DCompileFromFile(w.c_str(),nullptr,D3D_COMPILE_STANDARD_FILE_INCLUDE,entry,target,
       D3DCOMPILE_ENABLE_STRICTNESS | D3DCOMPILE_OPTIMIZATION_LEVEL3,0,&obj,&msg);
    if(msg) fprintf(stderr,"%s %s\n%s\n",path.c_str(),entry,(const char*)msg->GetBufferPointer());
    DX(hr); return obj;
}
VS vertex(string name,const char* fn){
    auto c=compile(name,fn,"vs_5_0"); VS v;
    DX(device->CreateVertexShader(c->GetBufferPointer(),c->GetBufferSize(),nullptr,&v));
    return v;
}
PS pixel(string name,const char* fn){
    auto c=compile(name,fn,"ps_5_0"); PS p;
    DX(device->CreatePixelShader(c->GetBufferPointer(),c->GetBufferSize(),nullptr,&p)); return p;
}
Tex texture(DXGI_FORMAT format,UINT flags,bool staging=false,bool mip=false){
    D3D11_TEXTURE2D_DESC td={};td.Width=W;td.Height=H;td.MipLevels=mip?0:1;
    td.SampleDesc.Count=1;td.ArraySize=1;td.Format=format;
    td.Usage=staging?D3D11_USAGE_STAGING:D3D11_USAGE_DEFAULT;td.BindFlags=flags;
    td.CPUAccessFlags=staging?D3D11_CPU_ACCESS_READ:0;td.MiscFlags=mip?D3D11_RESOURCE_MISC_GENERATE_MIPS:0;
    Tex t;DX(device->CreateTexture2D(&td,nullptr,&t));return t;
}
Layer layer(bool mip=false){
    Layer l;l.tex=texture(DXGI_FORMAT_R16G16B16A16_FLOAT,D3D11_BIND_SHADER_RESOURCE|D3D11_BIND_RENDER_TARGET,false,mip);
    DX(device->CreateShaderResourceView(l.tex.Get(),nullptr,&l.srv));
    DX(device->CreateRenderTargetView(l.tex.Get(),nullptr,&l.rtv));return l;
}
SRV atlas(){
    constexpr unsigned N=4096;
    ifstream f("work/text.r8",ios::binary);vector<char> dat(N*N);
    if(!f.read(dat.data(),N*N))throw runtime_error("Generate work/text.r8 using src/letters.py");
    D3D11_TEXTURE2D_DESC td={};td.Width=N;td.Height=N;td.MipLevels=0; td.ArraySize=1;
    td.Format=DXGI_FORMAT_R8_UNORM;td.SampleDesc.Count=1;td.Usage=D3D11_USAGE_DEFAULT;
    td.BindFlags=D3D11_BIND_SHADER_RESOURCE|D3D11_BIND_RENDER_TARGET;td.MiscFlags=D3D11_RESOURCE_MISC_GENERATE_MIPS;
    Tex t;DX(device->CreateTexture2D(&td,nullptr,&t));
    ctx->UpdateSubresource(t.Get(),0,nullptr,dat.data(),N,0);
    SRV s; DX(device->CreateShaderResourceView(t.Get(),nullptr,&s));ctx->GenerateMips(s.Get()); return s;
}
map<pair<unsigned,unsigned>,Buffer> grids;
Buffer grid(unsigned x,unsigned y){
   auto k=make_pair(x,y);if(grids.count(k))return grids[k];
   vector<unsigned> inds(x*y*6);unsigned cursor=0;
   for(unsigned j=0;j<y;j++)for(unsigned i=0;i<x;i++){
       unsigned a=j*(x+1)+i,b=a+x+1;
       for(unsigned v:{a,a+1,b,b,a+1,b+1})inds[cursor++]=v;
   }
   D3D11_BUFFER_DESC b={};b.ByteWidth=UINT(inds.size()*sizeof(unsigned));b.Usage=D3D11_USAGE_IMMUTABLE;b.BindFlags=D3D11_BIND_INDEX_BUFFER;
   D3D11_SUBRESOURCE_DATA init={};init.pSysMem=inds.data();
   Buffer buf;DX(device->CreateBuffer(&b,&init,&buf));grids[k]=buf;return buf;
}
void init(){
   Ptr<IDXGIFactory1> fac;DX(CreateDXGIFactory1(IID_PPV_ARGS(&fac)));
   Ptr<IDXGIAdapter1> gpu; SIZE_T best=0;
   for(unsigned i=0;;i++){
       Ptr<IDXGIAdapter1> a;if(fac->EnumAdapters1(i,&a)==DXGI_ERROR_NOT_FOUND)break;
       DXGI_ADAPTER_DESC1 desc={};a->GetDesc1(&desc);
       if(desc.Flags&DXGI_ADAPTER_FLAG_SOFTWARE)continue;
       if(!gpu||desc.DedicatedVideoMemory>best){gpu=a;best=desc.DedicatedVideoMemory;}
   }
   D3D_FEATURE_LEVEL fl=D3D_FEATURE_LEVEL_11_0;
   DX(D3D11CreateDevice(gpu.Get(),gpu?D3D_DRIVER_TYPE_UNKNOWN:D3D_DRIVER_TYPE_HARDWARE,nullptr,
      0,&fl,1,D3D11_SDK_VERSION,&device,nullptr,&ctx));
   if(gpu){ DXGI_ADAPTER_DESC1 d;gpu->GetDesc1(&d);fprintf(stderr,"Rendering on %ls\n",d.Description); }
}
void bindRT(ID3D11RenderTargetView* r,ID3D11DepthStencilView* d=nullptr){
   ctx->OMSetRenderTargets(r?1:0,r?&r:nullptr,d);
}
void source(ID3D11ShaderResourceView* s){ctx->PSSetShaderResources(1,1,&s);}
int run(int argc, char**argv){
   if(argc!=6 && argc!=7)throw runtime_error("projector width height samples shutter_seconds list.txt [reel.txt]");
   W=stoi(argv[1]);H=stoi(argv[2]);int count=stoi(argv[3]);double shutter=stod(argv[4]);
   if(W<16||H<16||W>8192||H>8192||count<1||count>256)throw runtime_error("bad size or sample count");
   _setmode(_fileno(stdout),_O_BINARY);
   ifstream timing(argv[5]);vector<double> times;double tm;while(timing>>tm)times.push_back(tm);
   if(times.empty())throw runtime_error("No times provided");
   ifstream script(argc==7?argv[6]:(W<H?"src/portrait.txt":"src/show.txt")); vector<Shot> shots;
   while(script>>tm){Shot s;s.at=tm;unsigned cnt;script>>s.name>>cnt;
      for(unsigned i=0;i<cnt;i++){Pass p;script>>p.x>>p.y>>p.count;s.meshes.push_back(p);}shots.push_back(s);}
   if(shots.empty())throw runtime_error("Missing show.txt");
   init();auto type=atlas();
   auto buf=layer(),acc=layer(true);
   auto z=texture(DXGI_FORMAT_D32_FLOAT,D3D11_BIND_DEPTH_STENCIL);
   Ptr<ID3D11DepthStencilView> depth;
   DX(device->CreateDepthStencilView(z.Get(),nullptr,&depth));
   auto screen=texture(DXGI_FORMAT_R8G8B8A8_UNORM,D3D11_BIND_RENDER_TARGET);
   auto cpu=texture(DXGI_FORMAT_R8G8B8A8_UNORM,0,true);
   RTV out;DX(device->CreateRenderTargetView(screen.Get(),nullptr,&out));
   D3D11_VIEWPORT vp={0,0,float(W),float(H),0,1};ctx->RSSetViewports(1,&vp);
   D3D11_RASTERIZER_DESC rs={};rs.FillMode=D3D11_FILL_SOLID;rs.CullMode=D3D11_CULL_NONE;rs.DepthClipEnable=true;
   Ptr<ID3D11RasterizerState> state;DX(device->CreateRasterizerState(&rs,&state));ctx->RSSetState(state.Get());
   D3D11_BLEND_DESC blend={}; auto& a=blend.RenderTarget[0];a.BlendEnable=true;
   a.SrcBlend=a.SrcBlendAlpha=a.DestBlend=a.DestBlendAlpha=D3D11_BLEND_ONE;a.BlendOp=a.BlendOpAlpha=D3D11_BLEND_OP_ADD;a.RenderTargetWriteMask=15;
   Ptr<ID3D11BlendState> add;DX(device->CreateBlendState(&blend,&add));
   D3D11_SAMPLER_DESC sm={}; sm.Filter=D3D11_FILTER_MIN_MAG_MIP_LINEAR;sm.AddressU=sm.AddressV=sm.AddressW=D3D11_TEXTURE_ADDRESS_CLAMP;
   sm.MaxLOD=D3D11_FLOAT32_MAX;sm.ComparisonFunc=D3D11_COMPARISON_ALWAYS;
   Ptr<ID3D11SamplerState> samp; DX(device->CreateSamplerState(&sm,&samp));
   ctx->PSSetSamplers(0,1,samp.GetAddressOf());ctx->PSSetShaderResources(0,1,type.GetAddressOf());
   D3D11_BUFFER_DESC bd={};bd.ByteWidth=sizeof(params);bd.Usage=D3D11_USAGE_DEFAULT;bd.BindFlags=D3D11_BIND_CONSTANT_BUFFER;
   Buffer cb;DX(device->CreateBuffer(&bd,nullptr,&cb));
   ctx->PSSetConstantBuffers(0,1,cb.GetAddressOf());ctx->VSSetConstantBuffers(0,1,cb.GetAddressOf());
   ctx->IASetPrimitiveTopology(D3D11_PRIMITIVE_TOPOLOGY_TRIANGLELIST);
   auto flat=vertex("finish","Flat");auto final=pixel("finish","Output");
   auto fullscreen=[&](PS p){ctx->VSSetShader(flat.Get(),nullptr,0);ctx->PSSetShader(p.Get(),nullptr,0);ctx->Draw(3,0);};
   auto update=[&](){ctx->UpdateSubresource(cb.Get(),0,nullptr,&params,0,0);};
   vector<char> rgba(size_t(W)*H*4);map<string,Draw> progs;
   int step=std::max(1,int(count*.61));while(std::gcd(step,count)!=1)step++;
   int offsetStep=std::max(1,int(count*.32));while(std::gcd(offsetStep,count)!=1)offsetStep++;
   int num=0; const float zeros[4]={};
   for(double t:times){
      double now=t-floor(t/16.)*16.;
      int idx=0;while(idx+1<int(shots.size()) && now>=shots[idx+1].at)idx++;
      auto &s=shots[idx];auto &prog=progs[s.name];
      if(!prog.bg){
         fprintf(stderr,"Loading %s\n",s.name.c_str());prog.bg=pixel(s.name,"Backdrop");prog.combine=pixel(s.name,"Composite");
         if(!s.meshes.empty()){prog.vs=vertex(s.name,"Mesh");prog.ink=pixel(s.name,"Surface");}
      }
      ctx->ClearRenderTargetView(acc.rtv.Get(),zeros);
      for(int sample=0;sample<count;sample++){
         double tau=now+shutter*(((sample*step)%count+.5)/count-.5);
         if(idx==0&&tau<0)tau+=16;else if(idx+1==int(shots.size())&&tau>=16)tau-=16;
         else tau=std::clamp(tau,s.at,(idx+1<int(shots.size())?shots[idx+1].at:16.)-.00001);
         float x=(sample+.5f)/count-.5f;
         float y=((sample*offsetStep+count/3)%count+.5f)/count-.5f;
         params={float(W),float(H),float(tau),2.f/H,x,y,1.f/count,float(round(now*60)),0,0,0,0};update();
         source(nullptr);bindRT(buf.rtv.Get());fullscreen(prog.bg);
         if(!s.meshes.empty()){
            ctx->ClearDepthStencilView(depth.Get(),D3D11_CLEAR_DEPTH,1,0);bindRT(buf.rtv.Get(),depth.Get());
            ctx->VSSetShader(prog.vs.Get(),nullptr,0);ctx->PSSetShader(prog.ink.Get(),nullptr,0);
            for(unsigned j=0;j<s.meshes.size();j++){
               auto m=s.meshes[j];params.nx=m.x;params.ny=m.y;params.objects=m.count;params.part=j;update();
               auto ib=grid(m.x,m.y);ctx->IASetIndexBuffer(ib.Get(),DXGI_FORMAT_R32_UINT,0);
               ctx->DrawIndexedInstanced(m.x*m.y*6,m.count,0,0,0);
            }
         }
         bindRT(acc.rtv.Get());source(buf.srv.Get());ctx->OMSetBlendState(add.Get(),nullptr,0xffffffff);
         fullscreen(prog.combine);ctx->OMSetBlendState(nullptr,nullptr,0xffffffff);
      }
      bindRT(out.Get());ctx->GenerateMips(acc.srv.Get());source(acc.srv.Get());fullscreen(final);
      bindRT(nullptr);source(nullptr);ctx->CopyResource(cpu.Get(),screen.Get());D3D11_MAPPED_SUBRESOURCE read={};
      DX(ctx->Map(cpu.Get(),0,D3D11_MAP_READ,0,&read));
      for(int j=0;j<H;j++)memcpy(rgba.data()+j*W*4,(char*)read.pData+size_t(j)*read.RowPitch,W*4);
      ctx->Unmap(cpu.Get(),0);
      if(fwrite(rgba.data(),1,rgba.size(),stdout)!=rgba.size())throw runtime_error("Output interrupted");
      if(++num%60==0||num==int(times.size()))fprintf(stderr,"Frame %d/%zu, t=%.4f\n",num,times.size(),now);
   }
   fflush(stdout);return 0;
}
int main(int argc,char**argv){try{return run(argc,argv);}catch(exception& e){fprintf(stderr,"%s\n",e.what());return 2;}}
