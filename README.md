# Z-H264

> **Z 系开源项目导航**：本项目属于 Z 系开源生态。项目入口 [zpascal.net/capability/h264-codec.html](https://zpascal.net/capability/h264-codec.html) · 能力与下载总览 [zpascal.net](https://zpascal.net/) · 桌面工作台 [Z-Studio](https://zpascal.net/zstudio.html) · 开源主页 [GitHub @PassByYou888](https://github.com/PassByYou888) · 问题反馈 [Issues](https://github.com/PassByYou888/Z-H264/issues)

> 中文版：[README.md](README.md) | English version: [README_en.md](README_en.md)

> **开发理念：以人类为中心，借助 AI 的力量。** 老张的所有项目都坚持这一原则：离开 AI 之后，人类仍然可以胜任并接手现有的开发。例如，你现在使用一个仓库的代码继续开发，可以完全脱离 AI，依靠源码、文档和常规工程流程独立完成；AI 只是加速开发的力量，不是接手项目的门槛。

**一个纯 Pascal 的 H.264 Baseline 编解码库：Annex-B 裸流读写门面、底层编码器与解码器、片级并行多线程编码/多线程解码和 Win64 x64 SIMD 内核；仓库自带完整的 Z 系基础与光栅库依赖闭包，兼容 FPC 3.2.2 与 Delphi 13，GPL-3.0-or-later 许可证。**

---

## 这个仓库有什么用

- **H.264 Baseline 编码**：`TH264_Writer` 把 `TMRaster` 帧编码为 Annex-B 裸流（`.h264`），接口形状对齐 `TFFMPEG_Writer`。支持恒定 QP 与 ABR 码率控制、GOP / 关键帧间隔、分析级别、亚像素运动估计、多参考帧、自适应量化、色度 QP 偏移、环路去块、去块工作线程、忽略色度（luma-only）以及自动 SEI 参数摘要。
- **H.264 Baseline 解码**：`TH264_Reader` 按访问单元（access unit）为 Annex-B 裸流建索引，逐帧解码为 `TMRaster`，支持按帧号 / 按秒 Seek、关键帧判断与前后跳转、Fit 缩放、拷贝与零拷贝读取。底层 `TH264Decoder` / `TH264Reader` 支持 Baseline、单/多 slice、SPS/PPS 状态、环路去块与裁剪后的 planar 输出。
- **片级并行与多线程**：编码端支持 slice-parallel（sliced threads）多线程、`ThreadCount`（1..64）/ `MultithreadEnabled` / `AutoThreads` 自动线程池；解码端支持片级并行、半像素 hpel 行并行与去块平面并行（`DecoderThreadCount` / `DecoderMultithreadEnabled` / `DecoderDeblockMode`），单线程时保持原串行行为，多线程输出与单线程逐 bit 一致。
- **x64 SIMD 与纯 Pascal 回退**：Win64 x64 目标可选择链接 `h264_simd_x64.obj`、`pixel_x64.obj`、`frame_x64.obj`、`intra_pred_x64.obj`、`motion_comp_x64.obj`、`pixel_4x4_x64.obj`；其他平台或定义 `H264_PURE_PASCAL` 时自动/手动走纯 Pascal 路径，功能不变、速度下降。汇编源（`.asm` / `.s`）与目标文件随仓库一并提供。
- **自带依赖闭包，拿来就能编**：`src\` 之外只再需要 `dep\`；`dep\` 内是 H.264 本体实际引用到的 Z 系基础库（`Z.Core`、`Z.PascalStrings`、`Z.UnicodeMixedLib`、`Z.MemoryStream`、`Z.Geometry*`、`Z.Status`、`Z.Json`、`Z.ZDB*` 等）与光栅库（`Z.MemoryRaster`、`Z.Agg`、默认字体资源、MD5 对象文件等）的完整传递闭包，不依赖外部 DLL、不联网下载、不要求预装 Z 框架。
- **三台可运行实验台**：`_001_H264_ReaderWriterLab`（读写综合台，51 项自测）、`_002_H264_EncoderLab`（编码参数实验台，91 项自测）、`_003_H264_DecoderLab`（解码参数实验台，48 项自测）；三台均为 Lazarus / FPC LCL 工程，`-auto` 全部 PASS、退出码 0。
- **可修改、可集成**：纯源码交付，不依赖第三方编解码库或 FFmpeg；可只要 `src\` + `dep\`，也可只取 Reader 或 Writer 一侧的单元。`src\` 单元统一以 `H264.*` 命名，依赖库保留 `Z.*` 原名。

### 适用场景

- 需要在 FPC / Lazarus 或 Delphi 工程里内嵌一个源码可控的 H.264 Baseline 编码器或解码器的桌面工具、批处理与命令行程序。
- 只需要 Annex-B `.h264` 裸流读写，不想为这一项能力引入 FFmpeg、C 库或外部 DLL 的项目。
- 想直接拿到 `TMRaster` 像素帧、不需要自建 YUV 中转层的图像/视频实验与教学工程。
- 需要多线程编码、ABR 码控、多 slice 码流或基线级解码能力的轻量嵌入场景。

如果要解码普通网络视频（High profile、CABAC、B 帧、10-bit）、封装 MP4/MKV、播放音频或做通用播放器，本仓库不承担这些职责，应选择 FFmpeg 或 [Z-MediaKit](https://github.com/PassByYou888/Z-MediaKit) 等完整体系；本仓库可作为其底层 Baseline 编解码组件。

---

## 最小使用方式

```pascal
uses
  SysUtils, Z.MemoryRaster, H264.Writer, H264.Reader;

var
  W: TH264_Writer;
  R: TMRaster;
begin
  W := TH264_Writer.Create('out.h264');
  try
    W.Gop := 30;
    W.QParam := 26;
    if W.OpenH264Codec(320, 240, 30, W.Gop, 0, W.QParam) then
      begin
        // R 为 320x240 的 TMRaster 源帧；逐帧调用：
        // W.EncodeRaster(R);
        W.Flush; // 写完结并释放编码器；再次 Flush/CloseCodec/Destroy 幂等
      end;
  finally
    W.Free;
  end;
end;
```

```pascal
uses
  SysUtils, Z.MemoryRaster, H264.Reader;

var
  Rd: TH264_Reader;
  Raster: TMRaster;
begin
  Rd := TH264_Reader.Create('out.h264');
  try
    if Rd.Opened then
      while Rd.NextFrame do
        if Rd.ReadFrame(Raster, True) then
          begin
            // 这里可以使用解码后的 Raster；Fit 预缩放用 Rd.ResetFit(W, H)
          end;
  finally
    Rd.Free;
  end;
end;
```

更完整的参数与属性见 `src\H264.Reader.pas`、`src\H264.Writer.pas`、`src\H264.Parameters.pas` 头部注释，以及三台实验台右侧的说明面板。

### 构建与演示

演示工程文件由 `pmmake`（Pascal Make / Z-PasMake：<https://github.com/PassByYou888/Z-PasMake>）生成，工程路径全部为相对路径：`OtherUnitFiles = "..;..\..\src;..\..\dep"`，exe 输出到 `demo\Binary\`，中间文件在 `demo\Temp\`（均被 `.gitignore` 排除）。

```bat
pmmake demo\pmmake.pms --build --mode=Release
lazbuild demo\_001_H264_ReaderWriterLab\_001_H264_ReaderWriterLab.lpi
demo\Binary\_001_H264_ReaderWriterLab.exe -auto
```

三台实验台都支持 `-auto`（或 `--auto`）：执行完整自测、保存 `_screen.png` 与 `<exe>_run.log`、关闭窗口并以自测结果作为退出码：

- `_001_H264_ReaderWriterLab.exe -auto`：读写门面综合台，51 项 PASS / 0 FAIL。
- `_002_H264_EncoderLab.exe -auto`：编码参数实验台，91 项 PASS / 0 FAIL。
- `_003_H264_DecoderLab.exe -auto`：解码参数实验台，48 项 PASS / 0 FAIL。

当前仓库只有 3 个 Lazarus `.lpr`，因此 `demo\pmmake.pms` 生成 3 个 `.lpi`，暂无 `.dproj`（脚本保留 `kinds = both`，以后新增 `.dpr` 会自动生成对应 `.dproj`）。演示代码是 LCL 工程，只随 Lazarus / FPC 构建；`src\` + `dep\` 本身是纯 Pascal 单元，可供 Delphi 工程直接引用。

---

## 项目状态与边界

- **核心能力**：✅ H.264 Baseline 编码（IDR + P、4:2:0 8-bit、CAVLC）、Baseline 解码（单/多 slice、去块、planar 输出）、Annex-B 裸流读写门面、帧索引与 Seek、Fit / 零拷贝读取、slice-parallel 多线程编码与多线程解码、x64 SIMD 内核（Win64）。
- **编译器与平台验证**：✅ FPC 3.2.2（Windows x64，Lazarus Release）：`pmmake` 基线编译 3/3 通过，改名后再次编译 3/3 通过，三台 `-auto` 自测 51 / 91 / 48 全部 PASS、0 FAIL、exit 0，`pmmake` 幂等。⚠️ Delphi 13 Win64 在母体源码上通过编译验证，本次导出的仓库快照未再单独用 `dcc64` 复测。✅ Linux x86_64（FPC 3.2.2，2026-12-24）：`src` + `dep` 编译通过，控制台冒烟 `tests/linux_smoke/smoke_h264_linux.pas` 完成 128×96 5 帧编码→解码回环（单线程 / 固定 4 slice / 自动线程三种模式，平均亮度误差 1.05 / 1.28 / 1.16 LSB，exit 0）；LCL GUI demo 未在 Linux 构建。⚠️ 其他非 Win64 / ARM / 移动端走纯 Pascal 路径但未实测，需自行验证。
- **能力边界**：仅录/出 Baseline profile（`profile_idc = 66`），无 B 帧、无 CABAC、无 8×8 变换、无 High profile、无 10-bit；编码器只支持 IDR + P 帧；Reader 是帧索引 + 按需解码模型，不是流式播放器；不含 MP4 / MKV 封装、不含音频、不含网络协议栈；纯 Pascal 编码速度远低于 x264，高分辨率/高帧率场景请实测后再决定是否采用。x64 SIMD `.obj` 是 Win64 COFF，非 Win64 目标不能链接。
- **命名与依赖**：H.264 本体单元统一为 `H264.*`，以 `src\` 为唯一源码目录；`dep\` 是保留 `Z.*` 原名的 Z 系基础与光栅库闭包，不擅自剥离或改名。
- **许可证提示**：本仓库包含源自 Fev H.264（David Pethes，GPLv3-or-later）的 x64 汇编内核与编码器血缘，因此整体按 GPL-3.0-or-later 发布，详见下文与 [`LICENSE`](LICENSE)。

---

## 算法、著作权、专利与许可说明

> 本节不是法律意见。商业使用请结合所在法域咨询专业律师。

- **著作权与许可**：本仓库的原创代码、`demo\` 与文档由作者（老张 / PassByYou888）编写或整理，按根目录 [`LICENSE`](LICENSE) 的 **GNU General Public License v3.0 or later** 发布（Copyright (C) 2026 老张）。`src\` 中的 x64 汇编内核（`frame_x64.asm`、`intra_pred_x64.asm`、`motion_comp_x64.asm`、`pixel_x64.asm`、`x64inc.asm`）文件头注明源自 **Fev H.264**（Copyright (c) 2013-2018 David Pethes，GPLv3-or-later），编码器代码保留了 `fev_malloc` / `fev_free` 等移植痕迹；这些原始版权与许可声明均保留在源码内。GPLv3 要求分发（包括二进制分发）时提供对应源码并沿用 GPLv3 许可；如需要宽松许可证（例如 MIT）版本，必须移除 Fev 来源的汇编内核与相关编码器代码，本仓库未做这种剥离。
- **随仓库附带的第三方组件**：`dep\` 中除作者编写的 Z 系适配单元外，还包含 AGG 2.4 / AggPasMod（AGG 2.4 Public License）、IJG JPEG（IJG License，Thomas G. Lane）、pascal_jls（MIT）、CharLS 参考（BSD-3-Clause）、libwebp 派生（BSD-3-Clause，Google）、JsonDataObjects（MIT，Andreas Hausladen）、mbed TLS Blowfish（Apache-2.0，ARM Limited）、MD5 汇编（Peter Sawatzki / Maxim Masiutin，MPL-2.0 或 LGPL-3.0-or-later）、Serpent 参考实现（上游未附明确许可，列为残余风险）、Google Snappy 算法实现（BSD-3-Clause）；`Z.AES.pas` 与 `Z.Int128.pas` 仍带有 EldoS / Alexander Ionov 与 eStreamSoftware/delphi-int128 的历史来源注释，应按原归属保留并复核其许可。第三方组件的版权与许可仍归各自权利人；完整归属以本节与源文件头为准，商业分发前请自行核对并补齐相应许可文本。
- **格式与实现**：实现的是 ISO/IEC 14496-10（H.264 / MPEG-4 AVC）Baseline profile 子集与 Annex-B 字节流格式。ISO/IEC 标准文本本身受著作权保护，本仓库未附带规范文本；源码中的量化表、VLC 码表、扫描表等为互操作所需的规范定义数值。x64 SIMD 目标文件由仓库内汇编源在 Win64 环境生成/随仓库提供。
- **算法**：H.264 涉及的整数变换、量化、CAVLC、帧内/帧间预测、运动估计与环路去块均为公开的数学与工程方法；著作权保护具体代码表达，不延及抽象算法或格式思想，不同法域认定不同。
- **专利**：H.264 / AVC 不是免版税标准。历史上 MPEG LA（与 Via Licensing 于 2023 年合并为 Via LA）等专利池管理大量 H.264 专利；部分早期专利可能已到期，但专利具有地域性和时效性，改进专利或延续案可能仍有效。商业分发 H.264 编码器或解码器（尤其硬件产品或应用商店软件）在部分国家/地区可能需要取得专利许可；作者未做专利检索或 FTO 分析，也不提供任何专利许可（GPLv3 仅涉及代码著作权）。商业发布前请自行检索或咨询律师；需要免版税替代时可考虑作者的其他编解码仓库。
- **名称与标识**：`Z-H264`、`H.264`、`AVC`、`ISO/IEC 14496-10`、`Fev` 等名称仅用于说明格式兼容性与来源，不代表 ISO/IEC、MPEG、Via LA 或 Fev 的官方认证、赞助或背书。
- **无担保**：本项目按“现状”提供，不提供任何明示或暗示担保，使用风险由使用者自行承担，详见 [`LICENSE`](LICENSE)。

---

## 许可证

**GPL-3.0-or-later** —— 可自由使用、复制、修改、分发，分发衍生作品或二进制时须沿用 GPLv3 并提供对应源码，同时保留版权与许可声明。由于包含 Fev H.264（GPLv3-or-later）来源的汇编内核与编码器血缘，本仓库不适合直接以 MIT 等宽松许可证再发布。全文见 [`LICENSE`](LICENSE)。

---

## 依赖与仓库结构

- `src\` —— H.264 本体（48 个文件）：34 个 `.pas`、`H264.Platform.inc`、6 个 Win64 COFF `.obj`、5 个 `.asm`、2 个 GNU as `.s`。
- `dep\` —— 依赖闭包（302 个文件）：194 个 `.pas`、105 个 `.inc`、2 个 `.obj`、1 个 `MemoryRaster_DefaultFont.RES`。
- `demo\` —— 三台 Lazarus/FPC 实验台、`pmmake.pms` 与 `screenshots\` 截图目录。
- `source-data\` —— CodeBuilder 配置、PRU 任务单与 OX2 工作区/执行模型。
- 根目录 —— `README.md`、`README_en.md`、`llms.txt`、`LICENSE`（GPL-3.0-or-later 全文与 Fev 署名说明）、`.gitignore`。

**为什么需要 `dep\`**：`src\` 的 Reader / Writer 直接面对 `TMRaster` 与 `TPlanarImage`，依赖 `Z.MemoryRaster` 光栅库做图像读写与缩放；光栅库又依赖 `Z.Core`、`Z.PascalStrings`、`Z.UnicodeMixedLib`、`Z.MemoryStream`、`Z.Geometry2D/3D`、`Z.Status`、`Z.Agg` 等 Z 系基础单元。`dep\` 是按编译期真实引用关系算出的传递闭包，已包含这些单元、它们引用的 `.inc`、MD5 对象文件与内置字体资源（`Z.MemoryRaster.Font.inc` 通过 `{$RESOURCE}` 引用）。详见 [`dep/README.md`](dep/README.md)。

**编译路径**：把 `src\` 与 `dep\` 同时加入单元搜索路径即可（Lazarus 的 `OtherUnitFiles` / 命令行 `-Fu`，Delphi 的 Library Path 或 `-U`）；`{$I Z.Define.inc}` 等 include 指令按源文件所在目录相对解析，不需要额外 include 搜索路径。`src\H264.Platform.inc` 只在 Win64 x64 目标上定义 `H264_X64_SIMD`，其他目标自动编译纯 Pascal 路径；可在命令行定义 `H264_PURE_PASCAL` 强制走纯 Pascal 路径做对照。

---

## 相关项目：Z 系音视频技术体系

Z 系音视频技术体系由**音视频应用框架**、**基础视频支持库**和**基础音频支持库**组成。各仓库之间**没有强制代码依赖**，都能单独复制使用；但在技术体系上它们同属一个整体，由上层应用框架把编解码库集结成一套完整的纯 Pascal 媒体栈。

- **音视频应用框架（上层，集结编解码库）**
  - **[Z-MediaKit](https://github.com/PassByYou888/Z-MediaKit)** —— 纯 Pascal 音视频容器、播放与流媒体框架：原生完成 MP4 / MKV / FLAC 的封装与解封装，调度 H.264 / H.265 视频编解码与 MP3 / AAC / FLAC / Opus 音频编解码（在 `dep/` 中以 `Z.*` 原名随库提供），支持 RTSP / RTMP 推流拉流和以音频为主时钟的原生播放器。
  - **[MiniAudioPortPascal](https://github.com/PassByYou888/MiniAudioPortPascal)** —— 应用级 Pascal 音频框架：把 MP3 / AAC / FLAC / Opus 四个基础音频编解码库（以 `MA.MP3.*` / `MA.AAC.*` / `MA.FLAC.*` / `MA.Opus.*` 形态）连同 MiniAudio 引擎、播放与采集、混音和空间音效集结为一套统一的 `MA.*` 音频栈。
- **基础视频支持库（视频编解码，独立仓库）**
  - **[Z-H264](https://github.com/PassByYou888/Z-H264)** —— 纯 Pascal H.264 Baseline 编解码库：Annex-B 裸流读写门面、片级并行多线程编码、多线程解码、Win64 x64 SIMD，GPL-3.0-or-later。
  - **[Z-H265](https://github.com/PassByYou888/Z-H265)** —— 纯 Pascal H.265/HEVC 帧内 IRAP 编解码库：Annex-B 裸流读写门面、16x16 CTB 帧内编码与解码、片级并行多线程和帧级批解码、Win64 x64 SIMD，GPL-3.0-or-later。
  - **[Z-GIF](https://gitee.com/passbyyou888/Z-GIF)** —— 纯 Pascal GIF87a/GIF89a 编解码库：完整 LZW、精确/中位切分 256 色量化、Floyd-Steinberg 抖动、透明、隔行、delta 动画优化、逐帧合成、TMRaster 门面，GPL-3.0-or-later。
- **基础音频支持库（音频编解码，四个库互不依赖）**
  - **[Z-MP3](https://github.com/PassByYou888/Z-MP3)** —— 独立的纯 Pascal MP3 编解码库（MPEG-1 Layer III 编码器 + 解码器，支持 WAV / ID3 / Xing-LAME）。
  - **[Z-AAC](https://github.com/PassByYou888/Z-AAC)** —— 独立的纯 Pascal AAC-LC 编解码库（支持 ADTS / M4A / WAV 读写）。
  - **[Z-Flac](https://github.com/PassByYou888/Z-Flac)** —— 独立的纯 Pascal 原生 FLAC 编解码库。
  - **[Z-Opus](https://github.com/PassByYou888/Z-Opus)** —— 独立的纯 Pascal Opus（CELT-only）与 Ogg Opus 编解码库。
- **构建工具**：**[Z-PasMake / pmmake](https://github.com/PassByYou888/Z-PasMake)** —— 上述仓库的演示工程统一由 pmmake 生成与构建。

**本仓库在体系中的位置**：本仓库（Z-H264）是**基础视频支持库**，只负责 H.264 Baseline 视频编解码，不强制依赖其他编解码仓库。需要容器封装、播放、推流或音视频合流时用 [Z-MediaKit](https://github.com/PassByYou888/Z-MediaKit)（其 `dep/` 带入了本仓库的 `Z.h264.*` 单元）；[Z-H265](https://github.com/PassByYou888/Z-H265) 的 `dep/` 也保留了本仓库共享的 `Z.h264.Common` / `Stats` / `Types` 三个颜色转换单元。音频侧由四个**基础音频支持库**（[Z-MP3](https://github.com/PassByYou888/Z-MP3)、[Z-AAC](https://github.com/PassByYou888/Z-AAC)、[Z-Flac](https://github.com/PassByYou888/Z-Flac)、[Z-Opus](https://github.com/PassByYou888/Z-Opus)）和音频应用框架 [MiniAudioPortPascal](https://github.com/PassByYou888/MiniAudioPortPascal) 承担，并与本仓库在 Z-MediaKit 中汇合。

---

## 技术体系构成

按项目源码文件归类：

- H.264 视频编解码体系（S13）
- 渲染与图形体系（S09）
- 基础库体系（S01）

---

## 代码量统计

- 代码行（非空、非注释）：237,701 行
- 物理行：306,082 行
- 代码文件：348 个
- 语言构成：Pascal 235,858 行（99.2%）；ASM 1,843 行（0.8%）
- 统计口径：代码行为非空且非注释行，不统计二进制、窗体与工程描述文件。

---

## AI 重生成成本假设估算

> 说明：本仓库代码不一定是全部由 AI 生成，很多可能由人工编写；以下仅为“如果本项目全部代码由 AI 从零重新生成”的假设性估算，不代表实际发生费用。价格按 2026 年 12 月 API 标价（1 美元 ≈ 7.1 元人民币）；假设白天工作（不使用 DeepSeek 夜间空闲折扣），按统计学估算，平均每个项目会失败 3 次以上；这里按 3 次失败保守计算（1 次成功 + 3 次失败重试，共 4 次尝试），每轮尝试按源码 token 的输入 5 倍、输出 2 倍计算，不含缓存与 Batch 折扣。
>
> 所有项目都不是凭空造出来的，而是在反反复复的失败、跌倒与重试中不断尝试做出来的，这也是 AI 智能体开发项目的常态。在智能体与 AI 时代普及之前，作者经常推翻自己的设计与架构；每一次推翻都是一次进步，每一次推翻也都是从头再来。大家可以从 ZServer4D，以及从 ZNet 到 ZNetV2 等项目的演进中看到这种蛛丝马迹。

- 源码规模：约 2,851,484 tokens（按 3.34 字符/token 抽样换算）
- 假设 token 消耗：输入约 57,029,680 tokens、输出约 22,811,872 tokens
- DeepSeek（deepseek-v4-pro 白天价）：约 ¥1,129（$159）
- Claude（Claude Sonnet 5.5/5.6）：约 ¥2,429（$342）
- GPT（GPT-6.2 Sol）：约 ¥2,429（$342）

---

## 全部 Demo 界面截图

以下截图来自三台 Lazarus / FPC 实验台的 `-auto` 自测运行，已用仓库配套光栅库（MemoryRaster）转为质量 50 的 JPG，保存在 `demo\screenshots\`。

**_001_H264_ReaderWriterLab**：H.264 读写门面综合实验台，录制 / 播放 / 打开 `.h264` 裸流，支持关键帧跳转、Fit 缩放，内置 51 项自测。

![](demo/screenshots/_001_H264_ReaderWriterLab.jpg)

**_002_H264_EncoderLab**：编码参数实验台，逐项调节尺寸、帧率、GOP、QP、分析级别、亚像素、参考帧、ABR、环路去块、色度偏移与多线程参数，并可回读校验 PSNR，内置 91 项自测。

![](demo/screenshots/_002_H264_EncoderLab.jpg)

**_003_H264_DecoderLab**：解码参数实验台，逐帧解码与 Seek、解码去块模式、缩放与拷贝模式、多线程解码开关，内置 48 项自测。

![](demo/screenshots/_003_H264_DecoderLab.jpg)

---

## 授权与法律风险自评清单

> 本清单为工程自评，不构成法律意见，也不构成权利无瑕疵担保；使用或分发前请阅读根 `LICENSE`、`THIRD_PARTY_NOTICES.md` 与 `LICENSES/`。

- **根许可**：GPL-3.0-or-later（见根目录 `LICENSE`）；第三方组件保留其原许可，已尽量登记在 `THIRD_PARTY_NOTICES.md` 与 `LICENSES/`。
- **源码再分发**：保留根 `LICENSE`、版权声明、源文件头归属与第三方许可提示；修改第三方文件须保留原声明并注明修改。
- **二进制与模型分发**：随包附带本仓库的许可与第三方声明；若 Release 附件包含第三方库/模型，按上游要求附带其许可全文与归属。
- **商业/闭源分发**：GPL 代码及其衍生作品不得改为闭源专有许可；须按 GPL 提供对应源码并保留归属。第三方组件须逐项核对兼容性；未完成的以替换或取得授权为准。
- **专利与标准**：如涉及编解码、算法、模型或行业标准，仓库许可不授予专利许可，商业分发前自行做 FTO/专利评估。
- **无担保**：软件按“现状”提供，不附带适销性、特定用途适用性或不侵权担保，使用风险自担。
- **结论**：如不能接受上述任一残余风险，请先替换相关组件、取得授权或停止使用/分发。

## 关于作者

**老张（QQ: 600585）**

把 Z 系里积累的纯 Pascal H.264 Baseline 编解码器、读写门面、多线程编码/解码与实验台整理成一个自足仓库：不剥离 Z 系基础与光栅库依赖，克隆下来就能编译、运行、改参数。

欢迎提 Issue、PR 或直接拿去集成。采用前请务必自行编译并验证你的实际场景；涉及 Fev 来源代码与 H.264 专利时请遵守 GPLv3 与当地法律要求。

**2026**，持续维护中。
