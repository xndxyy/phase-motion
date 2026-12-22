"""Render selected times directly from the animation, optionally as a review contact sheet."""
import argparse,subprocess,pathlib,os,time
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
os.chdir(Path(__file__).resolve().parents[1])
def run(times,width,samples,shutter,folder,cols=0,save_frames=True,portrait=False,cover=False):
    assert width%16==0
    h=width*9//16
    if portrait:width,h=h,width
    root=Path(folder)
    root.mkdir(parents=True,exist_ok=True)
    timesfile=root/'times.txt'
    timesfile.write_text(''.join(f'{t:.9f}\n'for t in times))
    args=['work/projector.exe',str(width),str(h),str(samples),str(shutter),timesfile]
    if cover:args.append("src/cover.txt")
    if cols:
        w=min(288,width) if portrait else min(512,width);y=round(w*h/width);can=Image.new('RGB',(cols*w,(y+23)*((len(times)+cols-1)//cols)),(27,27,28))
        draw=ImageDraw.Draw(can);f=ImageFont.truetype(str(Path(os.environ.get('PHASE_FONT_DIR',Path(os.environ['WINDIR'])/'Fonts'))/'CascadiaMono.ttf'),14)
    start=time.time()
    with subprocess.Popen(args,stdout=subprocess.PIPE) as p:
        for i,t in enumerate(times):
            raw=p.stdout.read(width*h*4)
            if len(raw)!=width*h*4:
                raise RuntimeError(f'Stopped at {t}: {len(raw)} bytes.')
            im=Image.frombytes('RGBA',(width,h),raw).convert('RGB')
            if save_frames:im.save(root/f'{t:07.3f}.png',compress_level=2)
            if cols:
                x0=i%cols*w;y0=i//cols*(y+23);can.paste(im.resize((w,y),Image.Resampling.LANCZOS),(x0,y0))
                draw.text((x0+8,y0+y+3),f'{t:07.3f}',fill='#EAE7DE',font=f)
        if p.wait()!=0:raise RuntimeError('Renderer exited with an error')
    if cols:can.save(root/'sheet.jpg',quality=94,subsampling=0)
    print('Elapsed',round(time.time()-start,2))
if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('name')
    parser.add_argument('time',type=float,nargs='+')
    parser.add_argument('-w',type=int,default=960)
    parser.add_argument('-n',type=int,default=5)
    parser.add_argument('-s',type=float,default=.008)
    parser.add_argument('-c',type=int,default=0)
    parser.add_argument('--cover',action='store_true')
    parser.add_argument('--portrait',action='store_true')
    parser.add_argument('--sheet-only',action='store_true')
    a=parser.parse_args()
    run(a.time,a.w,a.n,a.s,Path('work')/a.name,a.c,not a.sheet_only,a.portrait,a.cover)
