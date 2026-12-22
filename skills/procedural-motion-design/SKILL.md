---
name: procedural-motion-design
description: "Direct, render and verify original motion posters, kinetic typography, audiovisual loops and portrait adaptations. Use for 动态海报、程序化动效、字标动画、卡点配乐、横竖版 or PHASE-style filmmaking, from studying a reference to editing and checking a finished video."
---

# Procedural motion design

Work in the user's language. For critique, give time-coded observations. For production, preserve approved versions, work in a new folder and deliver playable local files and editable sources.

## 1 · Find the action

- Record audience, duration, formats, soundtrack, exact title, brand constraints and available tools. Resolve only missing decisions that would change the work.
- Study authorized references at several moments. Note **what changes**, **what survives each cut** and **when the eye rests**. State viewing limits. Keep a source and rights log.
- Build a new sequence around one subject, a chain of verbs and a recurring detail. Create original lettering, staging, camera moves and sounds. Sketch the opening, the strongest contrast and the handoff to the first frame.

## 2 · Lock the clock

Use zero-based frames and an exclusive end. Duration T, rate F, sample rate S and tempo B give T×F frames, T×S samples per channel and T×B/60 beats. Leave space for the principal accent with a held image, sustained note or near silence.

From this skill's directory run the following with Python 3.11+. Interior cuts are in seconds.

```sh
python scripts/cues.py --seconds 16 --fps 60 --bpm 120 --cuts 2 4 6.5 9 11 14
```

For each row, specify incoming and outgoing shape, projection, type, sound and the action motivating the next cut. Sample the returned review times and the accent ±2 frames. Read the [PHASE case study](references/phase.md) for a worked example and an alternative brief.

## 3 · Prototype both compositions

- Choose an available renderer with deterministic sampling. Use geometry for changing silhouettes and self-occlusion, shader fields for fluid surfaces and vector masks for type. Fix the seed and share a single time source.
- Check silhouettes, counters and subject scale in a neutral pass. Then tune highlights, roughness, shadow, depth order and shutter. Use a stable reflection pattern to describe the changing surface.
- For portrait delivery, revisit the projection, travel axis, line breaks and margins. Match events across formats. Compare both at the same frame.
- Make a low-cost contact sheet first. Watch a rough loop twice at speed. Isolate one variable per revision and compare against the previous sample. Consult [production checks](references/production.md) for specific fixes.

## 4 · Score, render and verify

Synthesize or license sounds. Place transients on sample indices from the clock. Wrap reverb tails. Save a lossless mix. Check mono compatibility, true peak, loudness and the decoded hit. Render each master natively without duplicating the endpoint. Produce stills separately with zero shutter.

For a constant-rate MP4 use FFmpeg and FFprobe on PATH or supply `--bin`. Set the actual dimensions, duration, rate and channels. Use `--silent` for a file with no audio stream.

```sh
python scripts/audit.py film.mp4 --size 1920x1080 --seconds 16 --fps 60 --rate 48000 --channels 2
```

Read the JSON and exit status. Repair failures and rerun. Manually review readability, impact and loop velocity. Compare decoded audio with the mix. Report device listening and platform playback separately.

## 5 · Hand off

Give viewing links first. Include editable sources, timing sheet, rebuild steps, dependency versions, checksums and rights. Test an isolated copy. Exclude private paths, credentials, temporary plates and unlicensed dependencies. Respect the user's scope for any public distribution.
