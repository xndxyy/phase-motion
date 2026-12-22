# Rebuilding PHASE · 复现指南

For a quick look, download the [masters](https://github.com/xndxyy/phase-motion/releases/tag/v1.0.0). For a first edit, generate type and one contact sheet. All commands below run from the root of a **fresh copy**, in PowerShell.

## Environment · 环境

- Windows x64, a hardware Direct3D 11 device at feature level 11.0, MSVC with C++17, Windows SDK. Tested on an RTX 5060 Laptop GPU.
- Python 3.12.10 with the versions in [requirements.txt](../requirements.txt). For an isolated environment use the following commands. Keep assertions enabled for verification.
- For video and score, supply FFmpeg and FFprobe on PATH or set `PHASE_FFMPEG_BIN` to their directory. The pipeline needs image2pipe with RGBA raw frames, libx264, AAC, PCM, scale, loudnorm and the null muxer. No executables are bundled.
- Supply licensed font files in the Windows Fonts folder or place **all** required files in a folder referenced by `PHASE_FONT_DIR`. Exact names come from [letters.py](../src/letters.py).

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
```

| Role | Files |
|---|---|
| Sans and mono | `arial.ttf` · `arialbd.ttf` · `CascadiaMono.ttf` |
| Chinese | `NotoSansSC-VF.ttf` with a weight axis |
| Display and italic | `BASKVILL.TTF` · `BOD_I.TTF` · `BOD_BI.TTF` · `HATTEN.TTF` |

Exact fonts can vary by installation. Substitutions require reviewing tracking, variable axes, plate bounds and composition. Windows 下先确认八个字体文件齐全。缺字会列出具体文件名。可自行替换有权使用的字体，替换后需复查字距、板面尺寸与遮挡。

## 01　Compile and inspect · 编译与试帧

The build uses an active x64 toolchain or searches with vswhere. To choose one explicitly, set `VCBUILD` to your `vcvars64.bat` file. Build settings stay inside the subprocess. Use different names for later review sheets.

```powershell
.\src\build.cmd
python -B src/letters.py
python -B src/preview.py wide 0 1.86 2.85 5 7.4 8.8 9.4 12.1 14.5 15.983 -w 960 -n 5 -c 5
python -B src/preview.py phone 0 1.86 2.85 5 7.4 8.8 9.4 12.1 14.5 15.983 -w 960 -n 5 -c 5 --portrait
```

Open `work/wide/sheet.jpg` and `work/phone/sheet.jpg`. The renderer writes RGBA to stdout and diagnostics to stderr. It selects the reel by orientation. Each row in [show.txt](../src/show.txt) and [portrait.txt](../src/portrait.txt) contains a start time in seconds, shader name, mesh group count, then three integers per group for columns, rows and instances.

## 02　Sound and picture · 配乐与成片

```powershell
python -B src/score.py out/PHASE_Score.wav
python -B src/film.py out/PHASE_1080p60.mp4 -w 1920 -f 60 -n 19 -s 0.0075 -q 16.5 --preset fast -a out/PHASE_Score.wav
python -B src/film.py out/PHASE_4K60.mp4 -w 3840 -f 60 -n 17 -s 0.0075 -q 16.5 --preset medium -a out/PHASE_Score.wav
python -B src/film.py out/PHASE_Mobile60.mp4 -w 1920 -f 60 -n 19 -s 0.0075 -q 16.5 --preset fast --portrait -a out/PHASE_Score.wav
python -B src/posters.py
```

`-w` is the long edge, including on phones. `-n` sets samples per frame. `-s` sets the exposure in seconds. The posters use 29 spatial samples with zero shutter. Keep each new mix, film and poster in a fresh path. Different drivers, fonts or encoders can change bytes.

竖版的 `-w 1920` 输出 1080 × 1920。正式渲染前可用 `-w 480 -n 1 --preset ultrafast` 在新路径做低成本全片检查。海报走独立的封面构图。

## 03　Read back · 验收

```powershell
python -B src/readback.py out/PHASE_1080p60.mp4 proof/hd-rebuild -a out/PHASE_Score.wav
python -B src/readback.py out/PHASE_4K60.mp4 proof/uhd-rebuild -a out/PHASE_Score.wav
python -B src/readback.py out/PHASE_Mobile60.mp4 proof/phone-rebuild -a out/PHASE_Score.wav
python -B skills/procedural-motion-design/scripts/audit.py out/PHASE_1080p60.mp4 --fps 60 --seconds 16 --size 1920x1080
python -B docs/previews.py out work/review-media
```

Inspect the new `frames.jpg` and `report.json` in each proof folder. Compare the [release measurements](../proof/1080p.json). The last command creates an animated WebP and three stills in a new directory. Use `--cuts` with readback to sample around edits. The scene and timing checks in readback are specific to PHASE. Use the Skill's audit script for other constant-rate MP4s.

要改变总时长，需同步改动场次表、渲染器的时间回绕、片头局部时间、输出帧数、配乐长度及抽检窗口。只改场次表会改变分镜起点，无法改变总时长。
