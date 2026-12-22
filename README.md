[![PHASE · 相变 — polished metal ribbons around a black and ivory title](docs/media/cover.jpg)](https://github.com/xndxyy/phase-motion/releases/tag/v1.0.0)

<p align="center">
  <a href="README.zh-CN.md">简体中文</a>　 /　 <a href="https://github.com/xndxyy/phase-motion/releases/download/v1.0.0/PHASE_4K60.mp4"><b>4K film ↗</b></a>　 /　 <a href="https://github.com/xndxyy/phase-motion/releases/download/v1.0.0/PHASE_1080p60.mp4">Full HD</a>　 /　 <a href="https://github.com/xndxyy/phase-motion/releases/download/v1.0.0/PHASE_Mobile60.mp4">Portrait</a>　 /　 <a href="docs/build.md">Build</a>　 /　 <a href="skills/procedural-motion-design/SKILL.md">Skill</a>
</p>

# PHASE　相变

**One sphere. Five transformations. Sixteen seconds.**

A silver sphere slips through the P in PHASE. It opens into 59 plates, melts around a word and stretches into a bundle of wires. For a fraction of a second, all that remains is a red dot.

Then the dot takes over the screen.

[![Silent 16-second loop of PHASE, from silver lettering through a red burst and back to the title](docs/media/phase.webp)](https://github.com/xndxyy/phase-motion/releases/download/v1.0.0/PHASE_1080p60.mp4)

*Silent preview · 15 fps*　　[Download the 60 fps film with sound](https://github.com/xndxyy/phase-motion/releases/download/v1.0.0/PHASE_1080p60.mp4)

**Noncommercial use only.** You can study, adapt and share the work with credit under the [applicable licenses](docs/credits.md). Commercial use requires separate permission.

## 01　The cut at 09.00

![A red dot contracts, the ground turns red, and the word RIFT breaks through the shards](docs/media/cut.jpg)

**08.80**　Hold the eye.　　　 **09.00**　Invert the field.　　　 **09.70**　Read the word.

The cut starts in the soundtrack. As the wires converge, the mix drops almost to silence. At frame **540**, a bass impact lands and 556 shards fly out from the point. In the HD export, red coverage jumps from **0.22%** at 8.80 s to **73.78%** at 9.00 s. The loudest 10 ms window starts on that same frame.

Trace it through [the wires](src/wires.hlsl), [the fracture](src/shatter.hlsl), [the score](src/score.py) and [the decoded measurements](proof/1080p.json).

## 02　Five movements

| Time | Movement | What to follow |
|:---|:---|:---|
| 02.0–04.0 | [I　Solid](src/slats.hlsl) | Each plate takes its radius from a cross-section of the sphere. |
| 04.0–06.5 | [II　Liquid](src/liquid.hlsl) | An italic word bends in the reflection of a passing drop. |
| 06.5–09.0 | [III　Tension](src/wires.hlsl) | Silver filaments converge on the one point that stays red. |
| 09.0–11.0 | [IV　Rift](src/shatter.hlsl) | Two families of fragments spin around a broken letterform. |
| 11.0–14.0 | [V　Return](src/orbit.hlsl) | A twist moves along the ribbons until a sphere emerges. |

The [title](src/title.hlsl) occupies the two seconds on either side of the loop. At 14 seconds its local clock reads −2. The camera passes through zero as the film starts again.

## 03　A second camera

![Five portrait frames showing Solid, Liquid, Tension, Rift and Return](docs/media/portrait.jpg)

On a phone, PHASE occupies three lines. The drops close from above and below. The horizontal wire turns vertical. Both [wide](src/show.txt) and [portrait](src/portrait.txt) cuts share the same 32 beats.

## 04　Inside the studio

[**Build the film**](docs/build.md)　·　[**Study the shots**](skills/procedural-motion-design/references/phase.md)　·　[**Download the Skill**](https://github.com/xndxyy/phase-motion/releases/download/v1.0.0/procedural-motion-design.zip)

The [C++ projector](src/projector.cpp) draws into an offscreen Direct3D 11 target. [HLSL](src/core.hlsli) handles geometry, reflections and compositing. Python builds the type plates and synthesizes the score from oscillators and seeded noise. The [build guide](docs/build.md) lists Windows, compiler, GPU, font and encoder requirements.

**A first edit.** After building the projector and generating the type plates, slow the opening of the slats by changing `.73` to `1.10` in the `split` calculation in [slats.hlsl](src/slats.hlsl). Compare the spacing of the highlights in these frames.

```powershell
python -B src/preview.py slat-study 2.10 2.35 2.65 2.95 -w 960 -n 5 -c 4
```

**A different film.** The [production Skill](skills/procedural-motion-design/SKILL.md) includes a cue-sheet calculator, a video audit and the decisions behind the final cut. Extract the Skill folder into your agent's skills directory. Try this brief.

> Use $procedural-motion-design to make a 12-second loop about folded paper. Follow a single crease. Let the paper snap open at six seconds. Design separate compositions for a gallery screen and a phone.

## 05　Edition 1.0

| Picture | Format | Decode report |
|:---|:---|:---|
| [UHD](https://github.com/xndxyy/phase-motion/releases/download/v1.0.0/PHASE_4K60.mp4) | 3840 × 2160 · 60 fps | [960 frames](proof/4K.json) |
| [Full HD](https://github.com/xndxyy/phase-motion/releases/download/v1.0.0/PHASE_1080p60.mp4) | 1920 × 1080 · 60 fps | [960 frames](proof/1080p.json) |
| [Portrait](https://github.com/xndxyy/phase-motion/releases/download/v1.0.0/PHASE_Mobile60.mp4) | 1080 × 1920 · 60 fps | [960 frames](proof/portrait.json) |

All three films carry a 48 kHz stereo AAC mix. The decoded HD track measures −14.16 LUFS integrated and −2.1 dBTP. [Timing checks](proof/transport.json) cover every frame.

[WAV master](https://github.com/xndxyy/phase-motion/releases/download/v1.0.0/PHASE_Score.wav)　 /　 [Wide poster](https://github.com/xndxyy/phase-motion/releases/download/v1.0.0/PHASE_Cover_4K.png)　 /　 [Phone poster](https://github.com/xndxyy/phase-motion/releases/download/v1.0.0/PHASE_Cover_Mobile.png)　 /　 [Source](https://github.com/xndxyy/phase-motion/releases/download/v1.0.0/PHASE_Source.zip)　 /　 [SHA-256](https://github.com/xndxyy/phase-motion/releases/download/v1.0.0/SHA256SUMS.txt)

---

**PHASE　相变**　·　[xndxyy](https://github.com/xndxyy/phase-motion)　·　[Credits and permissions](docs/credits.md)　·　[Production log](error_correction.md)

Code and Skill · [PHASE Noncommercial 1.0](LICENSE)　 /　 Film, music, artwork and public documentation · [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/)
