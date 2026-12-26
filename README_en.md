# Z-H264

> **Z-series open-source navigation**: this project is part of the Z-series open-source ecosystem. Project entry [zpascal.net/capability/h264-codec.html](https://zpascal.net/capability/h264-codec.html) · Capability and download overview [zpascal.net](https://zpascal.net/) · Desktop workbench [Z-Studio](https://zpascal.net/zstudio.html) · GitHub [@PassByYou888](https://github.com/PassByYou888) · Feedback [Issues](https://github.com/PassByYou888/Z-H264/issues)

> Chinese version: [README.md](README.md) | English version: [README_en.md](README_en.md)

> **Development philosophy: human-centered, AI-assisted.** All of Lao Zhang's projects follow this principle: without AI, people can still competently take over and continue the existing development. For example, you can take a repository's code and carry on development completely independently of AI, relying on the source code, documentation and standard engineering workflows; AI is a force that accelerates development, not a barrier to taking over a project.

**A pure-Pascal H.264 Baseline codec library: an Annex-B elementary stream Reader/Writer facade, a low-level encoder and decoder, slice-parallel multithreaded encoding and multithreaded decoding, and Win64 x64 SIMD kernels; the repository ships the complete Z-framework base and raster-library dependency closure, builds with FPC 3.2.2 and Delphi 13, and is licensed under GPL-3.0-or-later.**

---

## What this repository is for

- **H.264 Baseline encoding**: `TH264_Writer` encodes `TMRaster` frames into an Annex-B elementary stream (`.h264`) with an API shaped like `TFFMPEG_Writer`. It supports constant QP and ABR rate control, GOP/key-frame interval, analysis level, sub-pixel motion estimation, multiple reference frames, adaptive quantization, chroma QP offset, in-loop deblocking, a deblock worker thread, luma-only mode, and an automatic SEI parameter summary.
- **H.264 Baseline decoding**: `TH264_Reader` indexes an Annex-B stream by access unit and decodes frames into `TMRaster`, with seek by frame index or seconds, key-frame checks and prev/next key jumps, Fit scaling, and copy or zero-copy reads. The low-level `TH264Decoder` / `TH264Reader` support Baseline, single or multiple slices, SPS/PPS state, in-loop deblocking, and cropped planar output.
- **Slice parallelism and multithreading**: the encoder offers slice-parallel (sliced threads) encoding with `ThreadCount` (1..64) / `MultithreadEnabled` / `AutoThreads`; the decoder parallelizes slice decoding, half-pixel hpel row processing and deblock planes (`DecoderThreadCount` / `DecoderMultithreadEnabled` / `DecoderDeblockMode`). The single-thread path keeps the original serial behavior, and multithreaded output is bit-identical to it.
- **x64 SIMD with pure-Pascal fallback**: Win64 x64 builds can link `h264_simd_x64.obj`, `pixel_x64.obj`, `frame_x64.obj`, `intra_pred_x64.obj`, `motion_comp_x64.obj`, and `pixel_4x4_x64.obj`; other targets, or builds defining `H264_PURE_PASCAL`, use the pure-Pascal path (same functionality, lower speed). Assembly sources (`.asm` / `.s`) and object files are included.
- **Self-contained dependency closure**: besides `src\` only `dep\` is needed. `dep\` is the full transitive closure of the Z-framework base units actually referenced by the codec (`Z.Core`, `Z.PascalStrings`, `Z.UnicodeMixedLib`, `Z.MemoryStream`, `Z.Geometry*`, `Z.Status`, `Z.Json`, `Z.ZDB*`, etc.) and the raster library (`Z.MemoryRaster`, `Z.Agg`, the built-in font resource, MD5 object files). No external DLLs, no downloads, no pre-installed Z framework.
- **Three runnable labs**: `_001_H264_ReaderWriterLab` (reader/writer workbench, 51 self-test checks), `_002_H264_EncoderLab` (encoder parameter lab, 91 checks), `_003_H264_DecoderLab` (decoder parameter lab, 48 checks). All three are Lazarus / FPC LCL projects; `-auto` passes with exit code 0.
- **Modifiable and integrable**: source-only delivery with no third-party codec library or FFmpeg. Take `src\` + `dep\`, or only the Reader or Writer side. Units in `src\` use the `H264.*` prefix; dependency units keep their original `Z.*` names.

### Typical uses

- Desktop tools, batch processors, and command-line programs that need an embeddable, source-controllable H.264 Baseline encoder or decoder in FPC / Lazarus or Delphi.
- Projects that only need Annex-B `.h264` elementary stream reading/writing and do not want FFmpeg, C libraries, or external DLLs.
- Image/video experiments and teaching projects that consume `TMRaster` frames directly without building a custom YUV bridge.
- Lightweight embedding scenarios needing multithreaded encoding, ABR rate control, multi-slice streams, or Baseline decoding.

If you need to decode ordinary Internet video (High profile, CABAC, B-frames, 10-bit), mux MP4/MKV, play audio, or build a general player, this repository does not cover that scope. Use FFmpeg or a fuller stack such as [Z-MediaKit](https://github.com/PassByYou888/Z-MediaKit); this repository can serve as a low-level Baseline codec component.

---

## Minimal usage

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
        // R is a 320x240 TMRaster source frame; for every frame call:
        // W.EncodeRaster(R);
        W.Flush; // finish writing and release the encoder; repeated Flush/CloseCodec/Destroy are idempotent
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
            // the decoded Raster is valid here; use Rd.ResetFit(W, H) for Fit scaling
          end;
  finally
    Rd.Free;
  end;
end;
```

See the header comments of `src\H264.Reader.pas`, `src\H264.Writer.pas`, and `src\H264.Parameters.pas`, plus the documentation panel in each lab, for the full parameter and property list.

### Build and demos

Demo project files are generated by `pmmake` (Pascal Make / Z-PasMake: <https://github.com/PassByYou888/Z-PasMake>) with relative paths only: `OtherUnitFiles = "..;..\..\src;..\..\dep"`, executables in `demo\Binary\`, intermediates in `demo\Temp\` (both ignored by `.gitignore`).

```bat
pmmake demo\pmmake.pms --build --mode=Release
lazbuild demo\_001_H264_ReaderWriterLab\_001_H264_ReaderWriterLab.lpi
demo\Binary\_001_H264_ReaderWriterLab.exe -auto
```

All three labs support `-auto` (or `--auto`): run the full self-test, save `_screen.png` and `<exe>_run.log`, close the window, and exit with the self-test result:

- `_001_H264_ReaderWriterLab.exe -auto`: reader/writer workbench, 51 PASS / 0 FAIL.
- `_002_H264_EncoderLab.exe -auto`: encoder parameter lab, 91 PASS / 0 FAIL.
- `_003_H264_DecoderLab.exe -auto`: decoder parameter lab, 48 PASS / 0 FAIL.

The repository currently contains 3 Lazarus `.lpr` projects, so `demo\pmmake.pms` generates 3 `.lpi` files and no `.dproj` (the script keeps `kinds = both`, so future `.dpr` projects get `.dproj` automatically). The demos are LCL projects and build only with Lazarus / FPC; `src\` + `dep\` are plain Pascal units usable directly from Delphi projects.

---

## Project status and limits

- **Core capabilities**: ✅ H.264 Baseline encoding (IDR + P, 4:2:0 8-bit, CAVLC), Baseline decoding (single/multi-slice, deblocking, planar output), Annex-B stream Reader/Writer facade, frame index and seek, Fit / zero-copy reads, slice-parallel multithreaded encoding and multithreaded decoding, x64 SIMD kernels (Win64).
- **Compiler and platform verification**: ✅ FPC 3.2.2 (Windows x64, Lazarus Release): `pmmake` baseline builds 3/3, post-rename builds 3/3, and `-auto` runs pass 51 / 91 / 48 with 0 FAIL and exit code 0; `pmmake` is idempotent. ⚠️ Delphi 13 Win64 compiled the mother tree before export, but this exported snapshot has not been re-checked with `dcc64`. ✅ Linux x86_64 (FPC 3.2.2, 2026-12-24): `src` + `dep` compile, and the console smoke `tests/linux_smoke/smoke_h264_linux.pas` passes a 5-frame 128x96 encode→decode round trip in three thread modes (single / fixed 4 slices / auto) with mean luma error 1.05 / 1.28 / 1.16 LSB, exit 0; the LCL GUI demos were not built on Linux. ⚠️ Other non-Win64 / ARM / mobile targets use the pure-Pascal path and are untested, so verify them yourself.
- **Capability limits**: Baseline profile only (`profile_idc = 66`): no B-frames, CABAC, 8x8 transform, High profile, or 10-bit. The encoder produces IDR + P frames only. The Reader is an indexed, on-demand decoder, not a streaming player. No MP4/MKV muxer, no audio, no network stack. Pure-Pascal encoding is much slower than x264; benchmark before using it for high resolution or high frame rate. The x64 SIMD `.obj` files are Win64 COFF and cannot be linked on other targets.
- **Naming and dependencies**: codec units use `H264.*` and live only in `src\`; `dep\` keeps the original `Z.*` names for the Z-framework base and raster library closure.
- **License note**: the repository includes x64 assembly kernels and encoder lineage from Fev H.264 (David Pethes, GPLv3-or-later), so the whole repository is released under GPL-3.0-or-later. See below and [`LICENSE`](LICENSE).

---

## Algorithm, copyright, patent, and license notes

> This section is not legal advice. Consult a qualified lawyer for commercial use in your jurisdiction.

- **Copyright and license**: the original code in `src\`, `demo\` and the documentation were written or assembled by the author (Lao Zhang / PassByYou888) and are released under the **GNU General Public License v3.0 or later** in [`LICENSE`](LICENSE) (Copyright (C) 2026 Lao Zhang). The x64 assembly kernels in `src\` (`frame_x64.asm`, `intra_pred_x64.asm`, `motion_comp_x64.asm`, `pixel_x64.asm`, `x64inc.asm`) carry headers stating they come from **Fev H.264** (Copyright (c) 2013-2018 David Pethes, GPLv3-or-later); the encoder code retains `fev_malloc` / `fev_free` porting traces. Original copyright and license notices are kept in the source files. GPLv3 requires providing corresponding source under GPLv3 when distributing (including binaries). A permissive (e.g. MIT) release would require removing the Fev-derived assembly kernels and related encoder code; that strip was not done here.
- **Bundled third-party components**: `dep\` contains author-written Z adapters together with AGG 2.4 / AggPasMod (AGG 2.4 Public License), IJG JPEG (IJG License, Thomas G. Lane), pascal_jls (MIT), CharLS reference (BSD-3-Clause), libwebp-derived code (BSD-3-Clause, Google), JsonDataObjects (MIT, Andreas Hausladen), mbed TLS Blowfish (Apache-2.0, ARM Limited), MD5 assembly (Peter Sawatzki / Maxim Masiutin, MPL-2.0 or LGPL-3.0-or-later), the Serpent reference port (no explicit upstream license text attached; residual risk), and the Google Snappy algorithm implementation (BSD-3-Clause). `Z.AES.pas` and `Z.Int128.pas` retain historical attribution notes to EldoS / Alexander Ionov and eStreamSoftware/delphi-int128 respectively; keep those attributions and verify their license status. Third-party copyrights and licenses remain with their owners; this section and the source headers are the attribution summary — verify and add full license texts before commercial redistribution.
- **Format and implementation**: this is a subset of ISO/IEC 14496-10 (H.264 / MPEG-4 AVC) Baseline profile and the Annex-B byte stream format. The ISO/IEC standard text is copyrighted and not included; quantization tables, VLC tables, scan tables, etc. are normative values needed for interoperability. The x64 SIMD object files are generated from the included assembly sources for Win64 and shipped with the repository.
- **Algorithms**: integer transform, quantization, CAVLC, intra/inter prediction, motion estimation, and in-loop deblocking are public mathematical and engineering methods. Copyright protects concrete code expression, not abstract algorithms or format ideas; jurisdictions differ.
- **Patents**: H.264 / AVC is not royalty-free. Historically, patent pools such as MPEG LA (merged with Via Licensing into Via LA in 2023) managed many H.264 patents. Some early patents may have expired, but patents are territorial and time-limited, and improvement or continuation patents may remain in force. Commercial distribution of an H.264 encoder or decoder (especially hardware or app-store software) may require patent licenses in some countries. The author performed no patent search or FTO analysis and grants no patent license (GPLv3 covers copyright only). Search patents or consult a lawyer before commercial release; consider the author's other codec repositories for royalty-free alternatives.
- **Names and marks**: `Z-H264`, `H.264`, `AVC`, `ISO/IEC 14496-10`, and `Fev` are used only to describe format compatibility and origin; they do not imply endorsement, certification, or sponsorship by ISO/IEC, MPEG, Via LA, or Fev.
- **No warranty**: provided "as is", without express or implied warranty; use at your own risk. See [`LICENSE`](LICENSE).

---

## License

**GPL-3.0-or-later** — free to use, copy, modify, and distribute; derivatives and binaries must remain GPLv3 with corresponding source and retained copyright/license notices. Because the repository includes Fev H.264 (GPLv3-or-later) assembly kernels and encoder lineage, it cannot be re-released as MIT-style permissive code as-is. Full text in [`LICENSE`](LICENSE).

---

## Dependencies and repository layout

- `src\` — H.264 codec (48 files): 34 `.pas`, `H264.Platform.inc`, 6 Win64 COFF `.obj`, 5 `.asm`, 2 GNU as `.s`.
- `dep\` — Dependency closure (302 files): 194 `.pas`, 105 `.inc`, 2 `.obj`, 1 `MemoryRaster_DefaultFont.RES`.
- `demo\` — Three Lazarus/FPC labs, `pmmake.pms`, and the `screenshots\` folder.
- `source-data\` — CodeBuilder config, PRU job spec, OX2 workspace/model.
- Root files — `README.md`, `README_en.md`, `llms.txt`, `LICENSE` (full GPL-3.0-or-later text with Fev attribution), `.gitignore`.

**Why `dep\` is required**: the Reader / Writer in `src\` work directly with `TMRaster` and `TPlanarImage`, so they depend on the `Z.MemoryRaster` raster library for image access and scaling; the raster library in turn depends on `Z.Core`, `Z.PascalStrings`, `Z.UnicodeMixedLib`, `Z.MemoryStream`, `Z.Geometry2D/3D`, `Z.Status`, `Z.Agg`, and other Z-framework base units. `dep\` is the transitive closure computed from real compile-time references: units, their `.inc` files, the MD5 object files, and the built-in font resource referenced by `{$RESOURCE}` in `Z.MemoryRaster.Font.inc`. See [`dep/README_en.md`](dep/README_en.md).

**Build paths**: add both `src\` and `dep\` to the unit search path (Lazarus `OtherUnitFiles` / command-line `-Fu`; Delphi Library Path or `-U`). Include directives such as `{$I Z.Define.inc}` resolve relative to the source file, so no extra include search path is needed. `src\H264.Platform.inc` defines `H264_X64_SIMD` only for Win64 x64 targets; other targets compile the pure-Pascal path automatically. Define `H264_PURE_PASCAL` on the command line to force the pure-Pascal path for comparison.

---

## Related projects: the Z audio/video technology family

The Z audio/video family consists of **audio/video application frameworks**, **basic video support libraries** and **basic audio support libraries**. The repositories have **no mandatory code dependency** on each other and each can be used standalone, yet they belong to one technical whole: the upper-layer application frameworks gather the codec libraries into a complete pure-Pascal media stack.

- **Audio/video application frameworks (upper layer, gathering the codec libraries)**
  - **[Z-MediaKit](https://github.com/PassByYou888/Z-MediaKit)** — pure-Pascal audio/video container, playback and streaming framework: natively muxes and demuxes MP4 / MKV / FLAC, drives the H.264 / H.265 video codecs and the MP3 / AAC / FLAC / Opus audio codecs (shipped in its `dep/` under their original `Z.*` names), and provides RTSP/RTMP push and pull plus an audio-master A/V-synchronised native player.
  - **[MiniAudioPortPascal](https://github.com/PassByYou888/MiniAudioPortPascal)** — application-level Pascal audio framework: gathers the four basic audio codec libraries (as `MA.MP3.*` / `MA.AAC.*` / `MA.FLAC.*` / `MA.Opus.*`) with the MiniAudio engine, playback/capture, mixing and spatial audio into one unified `MA.*` audio stack.
- **Basic video support libraries (video codecs, standalone repositories)**
  - **[Z-H264](https://github.com/PassByYou888/Z-H264)** — pure-Pascal H.264 Baseline codec library: Annex-B stream Reader/Writer facade, slice-parallel multithreaded encoder, multithreaded decoder, Win64 x64 SIMD, GPL-3.0-or-later.
  - **[Z-H265](https://github.com/PassByYou888/Z-H265)** — pure-Pascal H.265/HEVC intra-IRAP codec library: Annex-B stream Reader/Writer facade, 16x16-CTB intra encoder and decoder, slice-parallel multithreading and frame-batch decoding, Win64 x64 SIMD, GPL-3.0-or-later.
  - **[Z-GIF](https://gitee.com/passbyyou888/Z-GIF)** — pure-Pascal GIF87a/GIF89a codec library: full LZW, exact/median-cut 256-colour quantisation, Floyd-Steinberg dithering, transparency, interlacing, delta-optimised animation, frame compositing, TMRaster facade, GPL-3.0-or-later.
- **Basic audio support libraries (audio codecs, mutually independent)**
  - **[Z-MP3](https://github.com/PassByYou888/Z-MP3)** — standalone pure-Pascal MP3 codec library (MPEG-1 Layer III encoder + decoder with WAV / ID3 / Xing-LAME support).
  - **[Z-AAC](https://github.com/PassByYou888/Z-AAC)** — standalone pure-Pascal AAC-LC codec library (ADTS / M4A / WAV I/O).
  - **[Z-Flac](https://github.com/PassByYou888/Z-Flac)** — standalone pure-Pascal native FLAC codec library.
  - **[Z-Opus](https://github.com/PassByYou888/Z-Opus)** — standalone pure-Pascal Opus (CELT-only) and Ogg Opus codec library.
- **Build tool**: **[Z-PasMake / pmmake](https://github.com/PassByYou888/Z-PasMake)** — generates and builds the demo projects of these repositories.

**Where this repository fits**: this repository (Z-H264) is a **basic video support library** covering only H.264 Baseline video coding and does not mandatorily depend on any other codec repository. For containers, playback, streaming or muxing audio with video use [Z-MediaKit](https://github.com/PassByYou888/Z-MediaKit) (its `dep/` carries this repository's `Z.h264.*` units). [Z-H265](https://github.com/PassByYou888/Z-H265)'s `dep/` also keeps this repository's shared `Z.h264.Common` / `Stats` / `Types` colour-conversion units. The audio side is covered by the four **basic audio support libraries** ([Z-MP3](https://github.com/PassByYou888/Z-MP3), [Z-AAC](https://github.com/PassByYou888/Z-AAC), [Z-Flac](https://github.com/PassByYou888/Z-Flac), [Z-Opus](https://github.com/PassByYou888/Z-Opus)) and the audio application framework [MiniAudioPortPascal](https://github.com/PassByYou888/MiniAudioPortPascal); they meet this library inside Z-MediaKit.

---

## Technology Systems

Classified by source files:

- H.264 Video Codec (S13)
- Rendering & Graphics (S09)
- Core Library (S01)

---

## Code Statistics

- Code lines (non-empty, non-comment): 237,701
- Physical lines: 306,082
- Code files: 348
- Language breakdown: Pascal 235,858 (99.2%); ASM 1,843 (0.8%)
- Counting rules: code lines are non-empty, non-comment lines; binaries and form/project descriptor files are excluded.

---

## Hypothetical AI Regeneration Cost Estimate

> Note: This repository was not necessarily written entirely by AI; much of the code may be human-written. The figures below are only a hypothetical budget for regenerating the entire codebase with AI from scratch, not actual expenses. Based on December 2026 API list prices (1 USD ≈ 7.1 CNY), assuming daytime work (no DeepSeek off-peak discount) and, based on statistical estimates, an average of 3 or more failed attempts per project; here we conservatively assume 3 failures (1 success + 3 failed retries = 4 attempts in total), with 5x source tokens for input and 2x for output per attempt, excluding caching and Batch discounts.
>
> No project is conjured out of thin air: every project is built through repeated failures, setbacks, and retries, which is the normal way an AI agent develops software. Before agents and the AI era became mainstream, the author also frequently overturned his own designs and architectures; each overturn was a step forward, and each overturn meant starting over from scratch. Traces of this evolution can be seen in projects such as ZServer4D and in the path from ZNet to ZNetV2.

- Source size: about 2,851,484 tokens (estimated at 3.34 characters/token)
- Estimated token consumption: about 57,029,680 input tokens, about 22,811,872 output tokens
- DeepSeek (deepseek-v4-pro daytime): about ¥1,129 ($159)
- Claude (Claude Sonnet 5.5/5.6): about ¥2,429 ($342)
- GPT (GPT-6.2 Sol): about ¥2,429 ($342)

---

## All demo screenshots

These screenshots come from `-auto` self-test runs of the three Lazarus / FPC labs and were converted to quality-50 JPG with the bundled MemoryRaster raster library; files live in `demo\screenshots\`.

**_001_H264_ReaderWriterLab**: reader/writer workbench — record, play, and open `.h264` elementary streams, jump between key frames, toggle Fit scaling; includes 51 built-in self-test checks.

![](demo/screenshots/_001_H264_ReaderWriterLab.jpg)

**_002_H264_EncoderLab**: encoder parameter lab — tune size, frame rate, GOP, QP, analysis level, sub-pixel search, reference frames, ABR, loop filter, chroma offset, and multithreading, then decode and verify PSNR; includes 91 built-in self-test checks.

![](demo/screenshots/_002_H264_EncoderLab.jpg)

**_003_H264_DecoderLab**: decoder parameter lab — frame-by-frame decode and seek, decoder deblock mode, scaling and copy mode, and multithreaded decoding switches; includes 48 built-in self-test checks.

![](demo/screenshots/_003_H264_DecoderLab.jpg)

---

## About the author

**Lao Zhang (QQ: 600585)**

This repository packages the pure-Pascal H.264 Baseline codec accumulated in the Z framework — reader/writer facade, multithreaded encoder/decoder, and three labs — as a self-contained repository that keeps the Z-framework base and raster-library dependencies instead of stripping them, so it builds, runs, and toggles parameters right after cloning.

Issues, PRs, and direct integration are welcome. Compile and verify your actual use case before adopting it; respect GPLv3 and local law where Fev-derived code and H.264 patents are involved.

**2026**, maintained.
