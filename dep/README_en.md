# dep — dependency directory notes

> Chinese version: [README.md](README.md) | English version: [README_en.md](README_en.md)

This directory is not an optional sample dependency: it is the minimal transitive closure required to compile the H.264 codec in `src\` and run the demos, containing **302 files** (194 `.pas`, 105 `.inc`, 2 `.obj`, 1 `.RES`). It is collected from the Z-framework base library and the raster library using real compile-time references (`uses` + `{$I}` + `{$L}` + `{$RESOURCE}`), keeping the original `Z.*` file names and encodings unchanged.

## Why the H.264 codec needs this directory

- `src\H264.Reader.pas`, `src\H264.Writer.pas`, and `src\H264.Image_LIB.pas` use `TMRaster`, `TPlanarImage`, and related types, which come from the `Z.MemoryRaster` raster library (including `Z.MemoryRaster.*`, `Z.Agg.*`, and the built-in font resource).
- The raster library in turn depends on Z-framework base units: core runtime and RTL adaptation, strings, streams, geometry, status/notify, JSON, compression/ciphers, ZDB2, MD5, and so on.
- `Z.Define.inc` is the shared switch/define file for Z units (cleaned for this repository: development-only local macros and private paths removed, required defines such as `SMALL_RASTER_FONT_Build_In` kept). Units include it with relative `{$I ...}` directives.
- The two `Z.MD5_*.obj` files are linked by `Z.MD5.pas` via `{$L .\...}`; the only raster resource, `MemoryRaster_DefaultFont.RES`, is referenced by `Z.MemoryRaster.Font.inc` via `{$RESOURCE}`. These binaries must stay in the same directory as their sources.

## Contents by purpose

| Group | Main files | Purpose |
|---|---|---|
| Build switches | `Z.Define.inc` | Platform/compiler/feature macros shared by Pascal units |
| Z core runtime | `Z.Core.pas` + `Z.Core.*.inc` (19), `Z.FPC.GenericList.pas`, `Z.Instance.Tool.pas` | Base types, threads/atomics/timers, generic lists, object base classes |
| Strings and utilities | `Z.PascalStrings.pas`, `Z.UPascalStrings.pas`, `Z.UnicodeMixedLib.pas`, `Z.MemoryStream.pas`, `Z.FragmentBuffer.pas`, `Z.HashList.Templet.pas`, `Z.ListEngine.pas`, `Z.TextDataEngine.pas`, `Z.Number.pas`, `Z.Int128.pas`, `Z.Parsing.pas`, `Z.UReplace.pas`, `Z.Expression.pas`, `Z.Cadencer.pas`, `Z.Notify.pas`, `Z.Status.pas`, `Z.Status.Exception_Helper.pas` | String/encoding conversion, memory streams, hash lists, parsing, status output |
| Geometry and math | `Z.Geometry2D.pas`, `Z.Geometry3D.pas`, `Z.Geometry.Low.pas`, `Z.Geometry.*.inc`, `Z.Line2D.Templet.pas`, `Z.OpCode.pas`, `Z.BulletMovementEngine.pas`, `Z.Snappy_Pas.pas` | 2D/3D geometry types and rectangle/scaling math |
| Data and serialization | `Z.Json.pas`, `Z.Json_*.inc`, `Z.Delphi.JsonDataObjects.pas`, `Z.ZDB2.pas`, `Z.DFE.pas`, `Z.Compress.pas`, `Z.LZ4_Pas.pas`, `Z.ZDB*` | Runtime configuration, compression and object stream dependencies |
| Hashing and ciphers | `Z.MD5.pas`, `Z.MD5_32.obj`, `Z.MD5_64.obj`, `Z.AES.pas`, `Z.Cipher.pas` + `Z.Cipher.*.inc` | Checksums and internal security dependencies |
| Raster library (MemoryRaster) | `Z.MemoryRaster.pas`, `Z.MemoryRaster.*.pas/.inc`, `Z.MemoryRaster.JPEG.*`, `Z.MemoryRaster.PNG.*`, `Z.MemoryRaster.WEBP.*`, `Z.JLS.*`, `MemoryRaster_DefaultFont.RES` | Image container, scaling, pixel formats, PNG/JPEG/WEBP/JPEG-LS codecs and built-in font |
| Vector rendering (Agg) | `Z.Agg.*.pas/.inc` (about 100 files) | Vector/filter/pixel-format backend for MemoryRaster |
| Other referenced units | `Z.DrawEngine.pas`, `Z.MemoryRaster.WEBP.pas`, etc. | Units referenced by the raster library or samples |

> `dep\` is not H.264-specific and does not include the codec units already in `src\`; abandoned display bridges such as `Z.DrawEngine.H264.pas` are outside this repository.

## How to configure the compiler

Add both directories to the **unit search path**:

- Lazarus: set the project's `OtherUnitFiles` to `..;..\..\src;..\..\dep` (relative to each project under `demo\`); the generated `.lpi` files already contain these three entries.
- FPC command line: `-Fu<repo>\src -Fu<repo>\dep` (use normal local paths as required by the compiler).
- Delphi: add `src` and `dep` to the project Search Path or global Library Path (`-U`).

No extra include search path is needed: include directives in `src\` are written as `{$I ..\dep\Z.Define.inc}` and `{$I H264.Platform.inc}`, and units in `dep\` write `{$I Z.Define.inc}`; all resolve relative to the source file's directory. `MemoryRaster_DefaultFont.RES` and `Z.MD5_*.obj` live in `dep\` and are located via the compiler's source-relative rules for `{$RESOURCE}` / `{$L}`; no copy to the output directory is required.

`src\H264.Platform.inc` defines `H264_X64_SIMD` only for Win64 x64 targets; other targets automatically use the pure-Pascal path. Define `H264_PURE_PASCAL` on the command line to force the pure-Pascal path. `Z.Define.inc` in `dep\` is adapted for both FPC 3.2.2 and Delphi 13; check conditional branches in `Z.Core` and the raster library before modifying it.

## Maintenance

- `dep\` is a dependency-closure snapshot, not a development entry for the Z main library. When upgrading the Z base or raster library, recompute the closure from the Z mother tree and replace this directory as a whole instead of editing individual units here.
- Units in `dep\` remain copyright of the author (老张 / PassByYou888) as part of the Z framework; this repository is distributed under GPL-3.0-or-later in the root `LICENSE`.
- The file list comes from real compile references. If a new unit in `src\` pulls in another Z unit, add the corresponding `.pas` / `.inc` / resource to `dep\` and run a full `pmmake` build again.