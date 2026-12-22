"""Inspect a local CFR MP4 with FFmpeg and FFprobe. Read-only, JSON to stdout."""
import argparse
import hashlib
import json
import os
import shutil
import subprocess
from fractions import Fraction
from pathlib import Path

def tool(name, folder):
    if folder:
        file = Path(folder) / (name + ('.exe' if os.name == 'nt' else ''))
        if file.is_file():
            return str(file.resolve())
    elif shutil.which(name):
        return shutil.which(name)
    raise SystemExit(f'Missing {name}. Supply --bin with both executables.')

def check(args):
    movie = str(args.movie.resolve(strict=True))
    probe = tool('ffprobe', args.bin)
    decoder = tool('ffmpeg', args.bin)
    def read(*options):
        out = subprocess.check_output([probe, '-v', 'error', *options, '-of', 'json', movie])
        return json.loads(out)
    streams = read('-show_streams')['streams']
    videos = [s for s in streams if s['codec_type'] == 'video']
    audio = [s for s in streams if s['codec_type'] == 'audio']
    if len(videos) != 1:
        raise SystemExit('Expected a single video stream.')
    video = videos[0]
    total = args.seconds * args.fps
    if min(args.seconds, args.fps) <= 0 or total.denominator != 1:
        raise SystemExit('Expected a positive whole number of frames.')
    stamps = read('-select_streams','v:0','-show_entries','frame=best_effort_timestamp_time')['frames']
    times = [Fraction(x['best_effort_timestamp_time']) for x in stamps]
    # Compare presentation times against the edit grid. Allow one stream tick or 1 us.
    tick = max(Fraction(1, 1000000), Fraction(video['time_base']))
    drift = max((abs(x-i/args.fps) for i,x in enumerate(times)), default=Fraction(0))
    size = f"{video['width']}x{video['height']}"
    checks = {
        'dimensions': size == args.size,
        'frame_count': len(times) == total,
        'average_rate': Fraction(video['avg_frame_rate']) == args.fps,
        'time_grid': bool(times) and drift <= tick and all(a < b for a,b in zip(times,times[1:])),
        'video_duration': abs(Fraction(video['duration']) - args.seconds) <= tick,
    }
    if args.silent:
        checks['no_audio'] = not audio
    else:
        checks['audio'] = len(audio) == 1 and int(audio[0]['sample_rate']) == args.rate and (
            int(audio[0]['channels']) == args.channels and
            abs(Fraction(audio[0]['duration']) - args.seconds) <= Fraction(1, 30))
    # Decode every stream through explicit raw codecs to support lean FFmpeg builds.
    cmd = [decoder,'-v','error','-xerror','-i',movie,'-map','0:v:0','-c:v','rawvideo']
    if audio:
        cmd += ['-map','0:a:0','-c:a','pcm_s16le']
    checks['decoded'] = subprocess.run([*cmd,'-f','null','-']).returncode == 0
    with open(movie,'rb') as f:
        digest = hashlib.file_digest(f,'sha256').hexdigest()
    if args.sha256:
        checks['sha256'] = args.sha256.lower() == digest
    return dict(file=args.movie.name, sha256=digest, size=size, frames=len(times),
                max_pts_error_s=float(drift), checks=checks, passed=all(checks.values()))

if __name__ == '__main__':
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('movie', type=Path)
    p.add_argument('--size', required=True, help='WIDTHxHEIGHT')
    p.add_argument('--seconds', type=Fraction, required=True)
    p.add_argument('--fps', type=Fraction, required=True)
    p.add_argument('--rate', type=int, default=48000)
    p.add_argument('--channels', type=int, default=2)
    p.add_argument('--bin', default=os.environ.get('PHASE_FFMPEG_BIN'))
    p.add_argument('--silent', action='store_true', help='Require a silent file without an audio track')
    p.add_argument('--sha256')
    report = check(p.parse_args())
    print(json.dumps(report, indent=2))
    raise SystemExit(0 if report['passed'] else 1)
