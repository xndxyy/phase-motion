"""Create the silent 16s loop and companion stills from the released films."""
from pathlib import Path
import argparse
import cv2
from PIL import Image

def main(src, dest):
    dest.mkdir(parents=True, exist_ok=False)
    hd = cv2.VideoCapture(str(src / 'PHASE_1080p60.mp4'))
    phone = cv2.VideoCapture(str(src / 'PHASE_Mobile60.mp4'))
    frames = []
    pairs = []
    impact = []
    for i in range(960):
        if not hd.grab() or not phone.grab():
            raise ValueError(f'Missing frame {i}')
        def plate(movie, size):
            ok, frame = movie.retrieve()
            if not ok:
                raise ValueError(f'Could not read frame {i}')
            rgb = cv2.cvtColor(cv2.resize(frame, size, interpolation=cv2.INTER_AREA), cv2.COLOR_BGR2RGB)
            return Image.fromarray(rgb)
        if i % 4 == 0:
            frames.append(plate(hd, (832,468)))
        if i in (528, 540, 582):
            impact.append(plate(hd, (544,306)))
        if i in (172, 299, 449, 582, 741):
            pairs.append(plate(phone, (324,576)))
    hd.release()
    phone.release()
    for name, plates in [('cut',impact),('portrait',pairs)]:
        w,h = plates[0].size
        canvas = Image.new('RGB', ((w+6)*len(plates)-6, h), '#181818')
        for i, panel in enumerate(plates):
            canvas.paste(panel, (i*(w+6),0))
        canvas.save(dest / (name+'.jpg'), quality=94, subsampling=0)
    with Image.open(src/'PHASE_Cover_4K.png') as cover:
        cover.convert('RGB').resize((1600,900), Image.Resampling.LANCZOS).save(
            dest/'cover.jpg', quality=93, subsampling=0)
    frames[0].save(dest/'phase.webp', save_all=True, append_images=frames[1:],
                   duration=[67,66,67]*80, loop=0, quality=80, method=5)

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('assets', type=Path)
    parser.add_argument('new_folder', type=Path)
    args = parser.parse_args()
    main(args.assets, args.new_folder)
