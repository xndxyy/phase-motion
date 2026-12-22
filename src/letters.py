"""Create one-channel press plates from installed fonts. No font files are bundled."""
from pathlib import Path
from PIL import Image,ImageFont,ImageDraw
import os
os.chdir(Path(__file__).resolve().parents[1])
fontdir=Path(os.environ.get('PHASE_FONT_DIR',Path(os.environ['WINDIR'])/'Fonts'))
fontnames={'grotesk':'arial.ttf','bold':'arialbd.ttf','mono':'CascadiaMono.ttf',
    'sc':'NotoSansSC-VF.ttf','didone':'BOD_I.TTF',
    'book':'BASKVILL.TTF','black':'HATTEN.TTF','slant':'BOD_BI.TTF'}
plates=[
 ('Cn','相','sc',820,0,820),('Ink','变','sc',820,0,820),
 ('Drop','Liquid','didone',620,-37,None),('Solid','Solid','book',400,-19,None),
 ('Cut','RIFT','black',850,21,None),('Wave','Tension','grotesk',350,-24,None),
 ('Loop','Return','didone',520,-21,None),('Sig','PHASE','bold',210,-9,None),
 ('Small','A study in motion','grotesk',88,-3,None),
 ('Fig1','I','book',180,0,None),('Fig2','II','book',180,3,None),('Fig3','III','book',180,3,None),
 ('Fig4','IV','book',180,0,None),('Fig5','V','book',180,0,None),
 ('St','凝固','sc',126,16,670),('Li','流动','sc',126,16,670),('Te','张力','sc',126,16,670),
 ('Ri','裂变','sc',126,16,670),('Re','回环','sc',126,16,670),
 ('Pxs','相  变','sc',128,4,720),('Tie','SOLID    LIQUID    TENSION    RIFT    RETURN','mono',69,0,None),
 ('Osc','OSCILLATION','mono',62,3,None),('PhaseIt','Phase','didone',246,-10,None),
 ('To','From a single drop.','book',108,-2,None),('Hel','形态研究','sc',92,13,530),
 ('Bare','MOTION STUDY','mono',69,4,None),('Dot','•','grotesk',86,0,None),
 ('Typ','Fluid mechanics','book',94,-3,None),('Index','I   —   V','book',106,1,None),
 ('Big','P H A S E','mono',75,2,None),('One','One drop.','didone',155,-6,None),
 ('Br','Break.','slant',178,-6,None),('Ens','再出发','sc',100,10,660)]
missing=[name for name in fontnames.values() if not (fontdir/name).is_file()]
if missing:
    raise SystemExit('Missing fonts: '+', '.join(missing)+'. See docs/build.md or set PHASE_FONT_DIR.')
def mask(s,face,h,track,w):
    f=ImageFont.truetype(str(fontdir/fontnames[face]),h)
    if w is not None:f.set_variation_by_axes([w])
    img=Image.new('L',(int(f.getlength(s)+h*2+len(s)*max(0,track)),int(h*2.5)))
    d=ImageDraw.Draw(img);pos=h/2
    for i,c in enumerate(s):
        if i:pos+=f.getlength(s[i-1]+c)-f.getlength(s[i-1])-f.getlength(c)
        d.text((round(pos),round(h*1.35)),c,font=f,fill=255,anchor='ls')
        pos+=f.getlength(c)+track
    assert img.getbbox() is not None,s
    return img.crop(img.getbbox())
sheets=[(a,mask(*p)) for a,*p in plates]
atlas=Image.new('L',(4096,4096));x=y=m=0;code=[]
for name,img in sorted(sheets,key=lambda x:-x[1].height):
    w,h=img.size
    if x+w+48>=4096:x=0;y+=m+48;m=0
    assert w+48<=4096 and y+h+48<4096,(name,x,y,w,h)
    m=max(m,h);atlas.paste(img,(x+24,y+24))
    code.append(f'static const float4 T{name}=float4({x+24},{y+24},{w},{h});')
    x+=w+48
# Custom S. Bézier data is in a 602 by 966 em bounding box.
def draw_s():
    # top right terminal to top, left bowl, central bridge, lower bowl, inner counter
    pts=[(598,293)]
    def curve(c1,c2,d):
        a,b=pts[-1]
        for j in range(1,101):
            u=j/100;v=1-u
            pts.append(tuple(x*v**3+3*y*v*v*u+3*z*v*u*u+w*u**3 for x,y,z,w in zip((a,b),c1,c2,d)))
    curve((596,100),(493,0),(303,0))
    curve((122,0),(15,112),(15,272))
    curve((15,457),(116,506),(281,562))
    curve((400,604),(425,625),(425,701))
    curve((425,770),(379,809),(304,809))
    curve((228,809),(180,757),(178,661))
    pts.append((0,661))
    curve((1,865),(116,966),(300,966))
    curve((489,966),(602,852),(602,691))
    curve((602,516),(513,459),(351,405))
    curve((222,361),(191,334),(191,260))
    curve((191,201),(231,157),(303,157))
    curve((375,157),(420,201),(423,293))
    im=Image.new('L',(1204,1932))
    ImageDraw.Draw(im).polygon([(round(2*a),round(2*b)) for a,b in pts],fill=255)
    return im
s_img=draw_s().resize((800,1284),Image.Resampling.LANCZOS)
assert y+m+60+1284<4096
atlas.paste(s_img,(24,2475));code.append('static const float4 TEss=float4(24,2475,800,1284);')
Path('work').mkdir(exist_ok=True)
Path('work/text.r8').write_bytes(atlas.tobytes())
Path('work/type.inc').write_text('\n'.join(code)+'\n',encoding='ascii')
print(len(code),'plates, total height',y+m+48)
