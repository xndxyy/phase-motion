"""Print frame-accurate shot ranges and review times. Python standard library."""
import argparse
from fractions import Fraction

def rows(seconds, fps, bpm, cuts, rate):
    if min(seconds, fps, bpm, rate) <= 0:
        raise ValueError('Time, fps, tempo and sample rate must be positive')
    points = [Fraction(0), *cuts, seconds]
    frames = [p * fps for p in points]
    if any(k.denominator != 1 for k in frames):
        raise ValueError('Put each boundary on an exact frame. Fractions like 1/3 are valid.')
    if any(a >= b for a, b in zip(points, points[1:])):
        raise ValueError('Cuts must increase strictly inside the duration')
    result = []
    for i, (a, b) in enumerate(zip(points, points[1:])):
        start, stop = int(frames[i]), int(frames[i+1])
        result.append((start, stop - 1, float(a), float(b), float(a*bpm/60),
                       round(rate*a), (start + stop - 1)//2))
    return result

def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--seconds', required=True, type=Fraction)
    ap.add_argument('--fps', required=True, type=Fraction)
    ap.add_argument('--bpm', required=True, type=Fraction)
    ap.add_argument('--rate', type=int, default=48000)
    ap.add_argument('--cuts', nargs='*', default=[], type=Fraction)
    a = ap.parse_args()
    try:
        table = rows(a.seconds, a.fps, a.bpm, a.cuts, a.rate)
    except ValueError as e:
        ap.error(str(e))
    print('| Frames (inclusive) | Seconds [in, out) | Beat offset | Start sample |')
    print('|---:|---:|---:|---:|')
    review = set()
    for start, last, t, end, beat, sample, middle in table:
        print(f'| {start}-{last} | {t:g}-{end:g} | {beat:g} | {sample} |')
        review.update((start, middle, last))
    print('\nReview times (s):', ' '.join(f'{float(i/a.fps):.8f}' for i in sorted(review)))
    print('Total beats:', a.seconds*a.bpm/60, '   Samples/channel:', a.seconds*a.rate)

if __name__ == '__main__':
    main()
