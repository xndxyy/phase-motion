"""Audit an exported motion study without a browser or external upload."""
import sys,math,hashlib,json,argparse,io,wave,os
if not __debug__: raise RuntimeError('Run without -O to retain verification checks')
import subprocess as sp
from pathlib import Path
import cv2
import numpy as np
from film import inspect,ffmpeg
from scipy.signal import resample_poly
cv2.setNumThreads(4)
def compact(x):return float(round(float(x),5))
def moments(a):return {k:compact(v) for k,v in [('min',np.min(a)),('mean',np.mean(a)),('median',np.median(a)),('max',np.max(a))]}
def audio_decode(p):
    wav=sp.check_output([ffmpeg,'-loglevel','error','-xerror','-i',str(p),'-map','0:a:0','-c:a','pcm_s16le','-ac','2','-ar','48000','-f','wav','pipe:1'])
    with wave.open(io.BytesIO(wav),'r')as fd:a=np.frombuffer(fd.readframes(48000*17),'<i2').reshape(-1,2).astype(float)/32768.
    return a
def loudness(p):
    r=sp.run([ffmpeg,'-hide_banner','-nostats','-i',str(p),'-map','0:a:0','-af','loudnorm=I=-14:TP=-1.4:LRA=8:print_format=json','-c:a','pcm_s16le','-f','null','-'],capture_output=True,check=True)
    s=r.stderr.decode('utf-8','replace')
    j=json.loads(s[s.rindex('{'):s.rindex('}')+1])
    return {k:float(j['input_'+k]) for k in ('i','lra','tp','thresh')}
def vol(a):return 20*np.log10(np.sqrt(np.mean(a*a))+1e-10)
def audio_check(movie,ref):
    a=audio_decode(movie);orig=audio_decode(ref)
    n=16*48000
    assert len(a)>=n and len(orig)==n
    m=a[:n].mean(1)
    shift=m[:2500]-orig[:2500].mean(1)
    A=np.sqrt(np.mean(m.reshape(-1,480)**2,axis=1)+1e-12)
    exp=20*np.log10(A)
    prev=vol(m[int(8.71*48000):int(8.93*48000)])
    boom=vol(m[int(9.*48000):int(9.21*48000)])
    corr=np.corrcoef(orig.flatten(),a[:n].flatten())[0,1]
    loud=loudness(movie)
    return {'decoded_samples_per_channel':len(a),'ref_samples':len(orig),'reference_correlation':compact(corr),'stereo_correlation':compact(np.corrcoef(a[:n].T)[0,1]),'peak_dbfs':compact(20*np.log10(abs(a).max())),'integrated_LUFS':loud['i'],'truepeak_dBTP':loud['tp'],'LRA_LU':loud['lra'],'pre_impact_dbfs':compact(prev),'impact_dbfs':compact(boom),'impact_contrast_dB':compact(boom-prev),'largest_10ms_rms_s':compact(A.argmax()/100),'seam_sample_step':compact(abs(a[0]-a[n-1]).max()),'seam_step_source':compact(abs(orig[0]-orig[n-1]).max()),'strongest_10ms_window_by_section_s':[compact((A[s:e].argmax()+s)/100) for s,e in [(0,200),(200,400),(400,650),(650,900),(900,1100),(1100,1400),(1400,1600)]]}
def read(movie,folder,soundtrack=None,filmstrip=False,seq=False):
    folder.mkdir(exist_ok=True,parents=True)
    meta=inspect(movie);videos=[s for s in meta['streams'] if s['codec_type']=='video'];sounds=[s for s in meta['streams'] if s['codec_type']=='audio']
    v=videos[0];fps=round(int(v['r_frame_rate'].split('/')[0])/int(v['r_frame_rate'].split('/')[1]))
    w,h=v['width'],v['height'];n=fps*16
    portrait=w<h
    fields=['width','height','pix_fmt','duration','r_frame_rate','nb_frames','codec_name','color_range','color_space','color_transfer','color_primaries','bit_rate']
    out={'file':movie.name,'bytes':movie.stat().st_size,'video':{k:v.get(k) for k in fields}}
    with movie.open("rb") as fd:out['sha256']=hashlib.file_digest(fd,'sha256').hexdigest()
    if sounds:
        out['audio']={k:sounds[0].get(k) for k in ['codec_name','duration','channels','sample_rate','bit_rate']}
    if soundtrack:out['listening_metrics']=audio_check(movie,soundtrack)
    times=[0.,.9,1.64,1.935,2.44,2.88,3.58,4.32,4.97,5.45,6.19,6.925,7.5,8.26,8.71,9.075,9.7,10.55,11.35,11.98,12.68,13.62,14.46,15.82]
    desired=[round(t*fps) for t in times]
    if seq:
        desired=sorted(set(max(0,min(n-1,round((s+j/30)*fps)))for s in [0,1.5,2,4,6.5,9,11,14,15.45,16]for j in (-4,-2,-1,0,1,2,4)))
    cap=cv2.VideoCapture(str(movie))
    assert cap.isOpened()
    smallFrames=[];small=[];lum=[];spread=[];reds=[];diff=[];sma=[]
    index=0
    while True:
        ret,im=cap.read()
        if not ret:break
        assert (h,w)==im.shape[:2]
        preview=cv2.resize(im,(144,256) if portrait else (256,144),interpolation=cv2.INTER_AREA)
        g=cv2.cvtColor(preview,cv2.COLOR_BGR2GRAY)
        b,l,r=cv2.split(preview)
        lum.append(float(g.mean()));spread.append(float(g.std()))
        reds.append(((r>159)&(b<100)&(l<100)).mean())
        if index in desired:
            thumb=cv2.resize(im,(216,384) if portrait else (360,202),interpolation=cv2.INTER_AREA)
            if seq:cv2.putText(thumb,f'{index/fps:6.3f}',(12,188),cv2.FONT_HERSHEY_SIMPLEX,.48,(140,133,132),1,cv2.LINE_AA)
            small.append(thumb)
        if index==0:first=preview.copy()
        else:
            diff.append(cv2.absdiff(prev,preview).mean())
            sma.append(cv2.absdiff(g,prevg).mean())
        prev=preview;prevg=g;index+=1
    cap.release()
    seam=cv2.absdiff(prev,first).mean()
    if filmstrip:
        cols=6 if portrait or seq else 4
        while len(small)%cols:small.append(np.zeros_like(small[0]))
        grid=np.vstack([np.hstack(small[i:i+cols]) for i in range(0,len(small),cols)])
        cv2.imwrite(str(folder/'frames.jpg'),grid,[cv2.IMWRITE_JPEG_QUALITY,95])
    out['measured']={'frames':index,'mean_luma_u8':moments(lum),'image_contrast_std_u8':moments(spread),'neighbor_rgb_mae_u8':moments(diff),'seam_rgb_mae_u8':compact(seam),'loop_first_last_around_seam':[compact(z) for z in diff[-3:]+[seam]+diff[:3]],'scene_cut_rgb_mae_u8':{str(k):compact(diff[round(k*fps)-1]) for k in [2,4,6.5,9,11,14]},'scarlet_fraction_before_at_after':[compact(reds[int(fps*k)])for k in [8.8,9.,9.5,11.]],'largest_change_times':[[round((k+1)/fps,4),compact(diff[k])]for k in sorted(range(len(diff)),key=lambda x:-diff[x])[:10]],'low_activity':[round((k+1)/fps,4)for k,d in enumerate(diff) if d<.161][:30]}
    ranges=[(0,2),(2,4),(4,6.5),(6.5,9),(9,11),(11,14),(14,16)]
    out['measured']['per_section_mean_change_u8']=[compact(np.mean(diff[int(x*fps):int(y*fps)-1])) for x,y in ranges]
    assert index==n==int(v['nb_frames'])
    assert abs(float(v['duration'])-16)<.001
    assert max(w,h)*9==min(w,h)*16 and v['pix_fmt']=='yuv420p' and v['codec_name']=='h264'
    assert seam<max(8.,np.median(diff)*2) and min(out['measured']['per_section_mean_change_u8'])>1.
    assert max(reds[9*fps:10*fps])>.39 and max(reds[:int(fps*8.75)])<.12
    if soundtrack:
        a=sounds[0];m=out['listening_metrics']
        assert m['reference_correlation']>.975 and m['truepeak_dBTP']<-.45 and m['impact_contrast_dB']>10
        assert len(sounds)==1 and a['codec_name']=='aac' and int(a['sample_rate'])==48000 and int(a['channels'])==2
        assert abs(float(a['duration'])-16)<.025 and fps==60 and max(w,h)>=1920
    out['passed']=True
    (folder/'report.json').write_text(json.dumps(out,indent=2,ensure_ascii=False),encoding='utf8')
    print(json.dumps(out,ensure_ascii=True))
if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('movie',type=Path);p.add_argument('folder',type=Path)
    p.add_argument('-a',type=Path)
    p.add_argument('--cuts',action='store_true')
    a=p.parse_args()
    read(a.movie,a.folder,a.a,True,a.cuts)
