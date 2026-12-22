"""PHASE offline renderer. Run from the project root, results are always new files."""
import os,sys,subprocess as sp,argparse,json,time,shutil
from pathlib import Path
root=Path(__file__).resolve().parents[1]
os.chdir(root)
def exe(name):
    toolsdir=os.environ.get('PHASE_FFMPEG_BIN','')
    found=shutil.which(name)
    candidates=[Path(toolsdir)/(name+'.exe')] if toolsdir else ([Path(found)] if found else [])
    for f in candidates:
        if f.is_file():return str(f)
    raise FileNotFoundError(name+' not found. Supply PHASE_FFMPEG_BIN.')
ffmpeg,probe=exe('ffmpeg'),exe('ffprobe')
def inspect(path):
    return json.loads(sp.check_output([probe,'-v','error','-show_streams','-show_format','-of','json',str(path)]))
def audio_args(path):
    return ['-c:a','aac','-b:a','288k','-ar','48000','-ac','2'] if path else ['-an']
def render(path,w,fps,samples,shutter,crf,audio=None,rate='medium',portrait=False):
    h=w*9//16
    assert not path.exists() and w%16==0 and h%2==0 and fps>0
    path.parent.mkdir(parents=True,exist_ok=True)
    if portrait:w,h=h,w
    times=Path('work')/(path.stem+'.times')
    times.write_text(''.join(f'{i/fps:.10f}\n' for i in range(fps*16)),encoding='ascii')
    args=['work/projector.exe',str(w),str(h),str(samples),str(shutter),str(times)]
    command=[ffmpeg,'-v','error','-xerror','-n','-f','image2pipe','-frame_size',str(w*h*4),'-vcodec','rawvideo','-pixel_format','rgba','-video_size',f'{w}x{h}','-framerate',str(fps),'-i','pipe:0']
    if audio:command+=['-i',str(audio),'-map','0:v:0','-map','1:a:0']
    command+=['-vf','scale=out_color_matrix=bt709:out_range=tv:flags=accurate_rnd+full_chroma_int,format=yuv420p','-c:v','libx264','-preset',rate,'-threads','8','-crf',str(crf),'-g',str(2*fps),'-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709','-color_range','tv']+audio_args(audio)+['-movflags','+faststart','-metadata','title=PHASE | 相变','-metadata','comment=Original procedural motion study. Synthetic soundtrack.',str(path)]
    start=time.monotonic()
    with sp.Popen(args,stdout=sp.PIPE) as p:
        with sp.Popen(command,stdin=p.stdout) as enc:
            p.stdout.close()
            e=enc.wait()
        r=p.wait()
    if e or r:raise RuntimeError(f'Render returned {r}, encoder {e}.')
    info=inspect(path);v=info['streams'][0]
    if int(v['nb_frames'])!=16*fps or abs(float(v['duration'])-16.)>.00001:raise ValueError(v)
    print(path, v['width'],v['height'],v['r_frame_rate'],v['nb_frames'],path.stat().st_size,round(time.monotonic()-start,1),'seconds')
def mux(movie,sound,path):
    assert not path.exists() and movie.is_file() and sound.is_file()
    path.parent.mkdir(parents=True,exist_ok=True)
    sp.run([ffmpeg,'-v','error','-n','-xerror','-i',str(movie),'-i',str(sound),'-map','0:v:0','-map','1:a:0','-c:v','copy']+audio_args(sound)+['-movflags','+faststart',str(path)],check=True)
if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('out',type=Path)
    p.add_argument('-w',type=int,default=1920)
    p.add_argument('-f',type=int,default=60)
    p.add_argument('-n',type=int,default=12)
    p.add_argument('-s',type=float,default=.0075)
    p.add_argument('-q',type=float,default=14)
    p.add_argument('-a',type=Path)
    p.add_argument('--mux',type=Path)
    p.add_argument('--portrait',action='store_true')
    p.add_argument('--preset',default='medium')
    opt=p.parse_args()
    if opt.mux:mux(opt.mux,opt.a,opt.out)
    else:render(opt.out,opt.w,opt.f,opt.n,opt.s,opt.q,opt.a,opt.preset,opt.portrait)
