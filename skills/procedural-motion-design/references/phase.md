# PHASE · one object, seven cues

A sphere enters the counter of a P. When its surface breaks into plates, the silhouette survives. The red reflection takes over the whole frame and eventually leads the eye home.

| Frames at 60 fps | Image | Sound | Hand-off |
|---|---|---|---|
| 0–119 | Orbit the title. Enter the P. | Ticks and low pulse | The counter becomes a camera aperture. |
| 120–239 | Open 59 slices of radius √(R²−x²). | Ratchet | Match the reflection as silver fills the lens. |
| 240–389 | Draw liquid past italic letters. | Pitched drops | Stretch a reflected line into a wave. |
| 390–539 | Contract 146 wire paths and four accents to a point. | A rise, then near silence | Leave the eye in the center. |
| 540–659 | Turn the ground red. Release 216 long shards and 340 small ones. | Bass sweep and metal | Spin the pieces inward. |
| 660–839 | Twist strips along a winding path. | Syncopated bass and stereo motion | Carry the red sphere into the type. |
| 840–959 | Open the paper field. Separate the Chinese characters. | Reprise with wrapped tails | Evaluate the opening trajectory at negative time. |

## Decisions that changed the film

- The A lost its crossbar, the P showed a join and the S pinched at the spine. Redraw the counters at final weight. Use a continuous Bézier silhouette for the S. Inspect the word with reflections disabled.
- On the phone, stack PH / AS / E. Rotate liquid travel onto the vertical axis. Reproject the explosion and ribbons. Keep each hit at its original sample.
- Pull the score back around 8.36 s. The hit at 9.00 s lands at frame 540 and sample 432000. Red coverage in the HD edit goes from 0.22% at 8.80 s to 73.78% at 9.00 s, where the strongest 10 ms RMS window starts.
- At 14 s the paper reveal originally jumped. Expand from the sphere. The revised adjacent-frame mean absolute RGB difference is 1.61 on a 256 × 144 thumbnail, compared with 60.19 at the intended cut. These values describe this edit only.
- For the loop, evaluate the title at t−16 in the closing shot. The camera continues through local time zero. Preserve both position and speed.

## Adapt the method

The [companion source](https://github.com/xndxyy/phase-motion/tree/v1.0.0) includes the renderer and score. Follow `docs/build.md` in a local copy. The two scene lists describe start time, shader, group count and grid parameters. The compositor accumulates shutter samples and reads rows using the staging texture pitch.

For a paper study, try 12 s at 30 fps and 100 BPM. Fold at 0 s, tension at 3 s, release at 6 s and flatten at 9 s. Let the crease carry across cuts. Use a dry snap at sample 288000 at 48 kHz. Reframe the crease diagonally on the phone. The result has 360 frames and 20 beats. Replace all scene-dependent assertions in the companion project when changing its timeline.
