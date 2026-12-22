[![相变 PHASE · 金属缎带与字标](docs/media/cover.jpg)](https://github.com/xndxyy/phase-motion/releases/tag/v1.0.0)

<p align="center">
  <a href="README.md">English</a>　 /　 <a href="https://github.com/xndxyy/phase-motion/releases/download/v1.0.0/PHASE_4K60.mp4"><b>下载 4K 正片 ↗</b></a>　 /　 <a href="https://github.com/xndxyy/phase-motion/releases/download/v1.0.0/PHASE_1080p60.mp4">高清横版</a>　 /　 <a href="https://github.com/xndxyy/phase-motion/releases/download/v1.0.0/PHASE_Mobile60.mp4">手机竖版</a>　 /　 <a href="docs/build.md">复现指南</a>　 /　 <a href="skills/procedural-motion-design/SKILL.md">制作 Skill</a>
</p>

# 相变　PHASE

**一颗银球，五次变形，十六秒。**

银球钻进字母 P 的空隙，沿着一道反光裂成 59 层薄片。薄片融成液滴，从斜体字边缘滑过，再拉成一束银丝。画面静下来，只剩一个红点。

下一拍，红点占满了屏幕。

[![16 秒无声循环，从银球穿字到红色爆发，再回到开场](docs/media/phase.webp)](https://github.com/xndxyy/phase-motion/releases/download/v1.0.0/PHASE_1080p60.mp4)

*无声预览 · 15 fps*　　[下载 60 fps 有声版](https://github.com/xndxyy/phase-motion/releases/download/v1.0.0/PHASE_1080p60.mp4)

**限非商业使用。** 允许按[相应许可](docs/credits.md)署名分享和改编，商用须另获授权。

## 01　把声音抽走，再让红色进来

![8.80 秒红点、9.00 秒红底、9.70 秒碎片中的字标](docs/media/cut.jpg)

**08.80**　视线停在红点　　 **09.00**　底色反转　　 **09.70**　碎片间露出字标

这次转场从听觉开始。银丝收紧时，混音先降到接近无声。第 **540** 帧，低频落下，556 枚碎片从原点向外飞散。高清横版里，红色覆盖率从 8.80 秒的 **0.22%** 跳到 9.00 秒的 **73.78%**。全片能量最高的 10 毫秒声音窗口，也从这一帧开始。

沿时间线读代码　[收束](src/wires.hlsl)　→　[碎裂](src/shatter.hlsl)　→　[声音设计](src/score.py)　→　[成片实测](proof/1080p.json)

## 02　五个动作

| 时间 | 段落 | 看哪里 |
|:---|:---|:---|
| 02.0–04.0 | [I　凝固](src/slats.hlsl) | 每一层薄片的半径都取自原球的截面，层片分开后还能认出球。 |
| 04.0–06.5 | [II　流动](src/liquid.hlsl) | 液滴经过字面，斜体字跟着反射曲面弯折。 |
| 06.5–09.0 | [III　张力](src/wires.hlsl) | 银丝起伏的幅度越来越小，最后视线被收进一个点。 |
| 09.0–11.0 | [IV　裂变](src/shatter.hlsl) | 长短两组碎片沿不同轨道旋转，让破开的字短暂露出来。 |
| 11.0–14.0 | [V　回环](src/orbit.hlsl) | 缎带的截面沿曲线扭转，红球从缝隙里重新出现。 |

[字标镜头](src/title.hlsl)跨过了循环接缝。全片走到 14 秒时，镜头的局部时间回到 −2 秒。接下来，摄影机沿着同一条轨迹穿过零点。

## 03　给手机换一个机位

![手机构图依次为凝固、流动、张力、裂变、回环](docs/media/portrait.jpg)

手机上，PHASE 拆成三行，液滴从上下两端靠近，爆发前的水平线竖了起来。[横版](src/show.txt)和[竖版](src/portrait.txt)共用同一条 32 拍的时间线。

## 04　拆开做一遍

[**复现指南**](docs/build.md)　·　[**逐镜笔记**](skills/procedural-motion-design/references/phase.md)　·　[**下载 Skill**](https://github.com/xndxyy/phase-motion/releases/download/v1.0.0/procedural-motion-design.zip)

[C++ 放映器](src/projector.cpp)用 Direct3D 11 离屏绘制。[HLSL](src/core.hlsli)负责几何、反射和合成。Python 生成字形图集，再用振荡器和固定种子的噪声合成配乐。编译环境、字体、显卡与编码器要求见[复现指南](docs/build.md)。

**课堂实验一　把薄片打开得慢一些**

完成编译和字形生成后，在 [slats.hlsl](src/slats.hlsl) 的 `split` 计算式里把 `.73` 改为 `1.10`。对照修改前后的四张试帧，观察高光之间的距离。两次运行给试帧目录取不同名字。

```powershell
python -B src/preview.py slat-study 2.10 2.35 2.65 2.95 -w 960 -n 5 -c 4
```

**课堂实验二　换一种材料**

将 [Skill](skills/procedural-motion-design/SKILL.md) 压缩包中的同名目录解压到智能体的技能目录。它包含分镜计算、声音设计、转场排错和视频验收工具。可以从这段委托开始。

> 用 $procedural-motion-design 做一条 12 秒的折纸循环短片。让观众始终看见同一条折痕，第 6 秒纸面弹开。给展厅大屏和手机分别设计构图。

## 05　原始交付

| 正片 | 规格 | 解码报告 |
|:---|:---|:---|
| [4K 横版](https://github.com/xndxyy/phase-motion/releases/download/v1.0.0/PHASE_4K60.mp4) | 3840 × 2160 · 60 fps | [960 帧](proof/4K.json) |
| [高清横版](https://github.com/xndxyy/phase-motion/releases/download/v1.0.0/PHASE_1080p60.mp4) | 1920 × 1080 · 60 fps | [960 帧](proof/1080p.json) |
| [手机竖版](https://github.com/xndxyy/phase-motion/releases/download/v1.0.0/PHASE_Mobile60.mp4) | 1080 × 1920 · 60 fps | [960 帧](proof/portrait.json) |

三版均使用 48 kHz 立体声 AAC。高清横版的解码响度为 −14.16 LUFS，真峰值为 −2.1 dBTP。[时间戳检查](proof/transport.json)覆盖全部帧。

[WAV 母带](https://github.com/xndxyy/phase-motion/releases/download/v1.0.0/PHASE_Score.wav)　 /　 [横版海报](https://github.com/xndxyy/phase-motion/releases/download/v1.0.0/PHASE_Cover_4K.png)　 /　 [竖版海报](https://github.com/xndxyy/phase-motion/releases/download/v1.0.0/PHASE_Cover_Mobile.png)　 /　 [源码包](https://github.com/xndxyy/phase-motion/releases/download/v1.0.0/PHASE_Source.zip)　 /　 [SHA-256 清单](https://github.com/xndxyy/phase-motion/releases/download/v1.0.0/SHA256SUMS.txt)

---

**相变　PHASE**　·　[xndxyy](https://github.com/xndxyy/phase-motion)　·　[致谢与许可](docs/credits.md)　·　[制作记录](error_correction.md)

代码和 Skill 采用 [PHASE 非商业许可 1.0](LICENSE)。成片、配乐、海报与公开文档采用 [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/)。
