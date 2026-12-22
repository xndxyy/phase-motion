"""Output print-quality presentation stills directly from geometry, without video compression."""
from pathlib import Path
import shutil
from preview import run
from PIL import Image
import sys
dest=Path(sys.argv[1]) if len(sys.argv)>1 else Path('out')
dest.mkdir(parents=True,exist_ok=True)
for mobile,tm,name,size in [(False,12.69,'PHASE_Cover_4K',3840),(True,12.72,'PHASE_Cover_Mobile',2560)]:
    final=dest/(name+'.png')
    if final.exists():raise SystemExit('Choose another folder to preserve '+str(final))
    work=Path('work')/name
    run([tm],size,29,0,work,0,True,mobile,True)
    p=work/f'{tm:07.3f}.png'
    with Image.open(p) as im:
        im.verify()
    shutil.copyfile(p,final)
    print(final,final.stat().st_size)
