# Production checks

## Geometry and time

For frame i, evaluate the scene at i/F. Clamp shutter samples inside the shot at hard cuts. Wrap them across the end only if both shots share a continuous trajectory. Keep subpixel jitter separate from time jitter. More samples help fast highlights, while a shorter shutter preserves type.

1. Check the unlit silhouette and its smallest important negative space.
2. Add a broad reflector and a narrow strip. Move the camera through a turn. If the shape disappears, change the reflection angle or silhouette.
3. Check the exact spelling and glyphs in both layouts. Render font masks into a private scratch directory. Disclose any font substitution.
4. Inspect two frames on each side of every cut. Render a complete small edit with audio, then a few full-resolution stress frames. Check dimensions and motion before committing to masters.

## Sound

Translate each cue time t into sample round(tS). Layer a short high-frequency edge, pitched body and centered decay for the principal hit. Offset quieter echoes between channels. Return tail samples beyond the loop to its beginning. Compare the 10 ms RMS envelope with cut markers. Inspect the sample step at the seam alongside adjacent steps. A high waveform correlation can coexist with audible clipping. Measure true peak and listen separately.

## Diagnostics

The audit expects one constant-rate video stream, duration metadata, timestamps starting at zero and a specified audio layout. It checks that every timestamp is within one stream tick or 1 µs of the expected grid, whichever is larger. Audio duration tolerance is 1/30 s. It performs a full FFmpeg decode. Supply `--sha256` to compare with an expected digest. Define different checks for variable-rate video, multiple mixes or an offset timeline.

| Symptom | Isolate | Retest |
|---|---|---|
| Popping seam | Compare the last-to-first RGB difference with nearby differences. Inspect velocity and exposure. | Watch three cycles with sound. Check for a duplicate endpoint. |
| Late hit | Compare frame time and decoded RMS peak. Check AAC padding and initial silence. | Inspect the intended frame ±2 and compare both channels. |
| Chopped frame | Verify byte count and row stride. Keep logs off the image pipe. | Pass eight known frames through the exact encoder. |
| Muddy letters | Disable glow and reflections one at a time. Check foreground depth. | Inspect thumbnails in both layouts. |
| Color leaks early | Plot accent-color coverage around the event. Look for shutter spill. | Inspect adjacent encoded frames. |
| Frozen motion | Measure neighboring frames within each shot. Locate intentional holds. | Confirm the hold ends on the intended frame. |

Record expected and observed values, file hashes, changes and unresolved limits. Only claim device listening, public availability or a clean rebuild after testing.
