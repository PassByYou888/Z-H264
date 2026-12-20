# dep —— 依赖目录说明

> 中文版：[README.md](README.md) | English version: [README_en.md](README_en.md)

本目录不是可选的“示例依赖”，而是 `src\` 里 H.264 本体能够编译、demo 能够运行所需的最小传递闭包，共 **302 个文件**（194 个 `.pas`、105 个 `.inc`、2 个 `.obj`、1 个 `.RES`）。它来自 Z 系基础库与光栅库，按编译期真实引用关系（`uses` + `{$I}` + `{$L}` + `{$RESOURCE}`）计算得出，保留 `Z.*` 原文件名与原始编码，没有改名。

## 为什么 H.264 本体需要这个目录

- `src\H264.Reader.pas` / `src\H264.Writer.pas` / `src\H264.Image_LIB.pas` 直接使用 `TMRaster`、`TPlanarImage` 等类型，依赖光栅库 `Z.MemoryRaster`（含 `Z.MemoryRaster.*`、`Z.Agg.*` 与默认字体资源）。
- 光栅库又依赖 Z 系基础库：核心运行时与 RTL 适配、字符串、流、几何、状态与通知、JSON、压缩/加密、ZDB2、MD5 等。
- `Z.Define.inc` 是所有 Z 系单元的总开关与公共定义文件（已做面向本仓库的清洗，去掉开发期本地宏与私有路径，保留 `SMALL_RASTER_FONT_Build_In` 等编译所需定义），各单元通过相对路径 `{$I ...}` 引用。
- 2 个 `Z.MD5_*.obj` 由 `Z.MD5.pas` 通过 `{$L .\...}` 链接；唯一的栅格资源 `MemoryRaster_DefaultFont.RES` 由 `Z.MemoryRaster.Font.inc` 通过 `{$RESOURCE}` 引用。这些二进制必须和源码放在同一目录。

## 目录内容（按用途分组）

| 分组 | 主要内容 | 说明 |
|---|---|---|
| 编译开关 | `Z.Define.inc` | 平台、编译器、功能宏；Pascal 单元共用的定义入口 |
| Z 核心运行时 | `Z.Core.pas` + `Z.Core.*.inc`（19 个）、`Z.FPC.GenericList.pas`、`Z.Instance.Tool.pas` | 基础类型、线程/原子/定时器、通用列表、对象基础类 |
| 字符串与工具库 | `Z.PascalStrings.pas`、`Z.UPascalStrings.pas`、`Z.UnicodeMixedLib.pas`、`Z.MemoryStream.pas`、`Z.FragmentBuffer.pas`、`Z.HashList.Templet.pas`、`Z.ListEngine.pas`、`Z.TextDataEngine.pas`、`Z.Number.pas`、`Z.Int128.pas`、`Z.Parsing.pas`、`Z.UReplace.pas`、`Z.Expression.pas`、`Z.Cadencer.pas`、`Z.Notify.pas`、`Z.Status.pas`、`Z.Status.Exception_Helper.pas` | 字符串/编码转换、内存流、哈希列表、解析与状态输出 |
| 几何与数学 | `Z.Geometry2D.pas`、`Z.Geometry3D.pas`、`Z.Geometry.Low.pas`、`Z.Geometry.*.inc`、`Z.Line2D.Templet.pas`、`Z.OpCode.pas`、`Z.BulletMovementEngine.pas`、`Z.Snappy_Pas.pas` | 2D/3D 几何类型与矩形/缩放运算 |
| 数据与序列化 | `Z.Json.pas`、`Z.Json_*.inc`、`Z.Delphi.JsonDataObjects.pas`、`Z.ZDB2.pas`、`Z.DFE.pas`、`Z.Compress.pas`、`Z.LZ4_Pas.pas`、`Z.ZDB*` | 运行时配置、压缩与对象流依赖 |
| 哈希与加密 | `Z.MD5.pas`、`Z.MD5_32.obj`、`Z.MD5_64.obj`、`Z.AES.pas`、`Z.Cipher.pas` + `Z.Cipher.*.inc` | 校验与内部安全依赖 |
| 光栅库（MemoryRaster） | `Z.MemoryRaster.pas`、`Z.MemoryRaster.*.pas/.inc`、`Z.MemoryRaster.JPEG.*`、`Z.MemoryRaster.PNG.*`、`Z.MemoryRaster.WEBP.*`、`Z.JLS.*`、`MemoryRaster_DefaultFont.RES` | 图像容器、缩放、像素格式、PNG/JPEG/WEBP/JPEG-LS 编解码与内置字体 |
| 矢量渲染（Agg） | `Z.Agg.*.pas/.inc`（约 100 个） | MemoryRaster 的矢量/滤镜/像素格式后端 |
| 其他被引用单元 | `Z.DrawEngine.pas`、`Z.MemoryRaster.WEBP.pas` 等 | 被光栅库或示例引用的配套单元 |

> 说明：`dep\` 不是 H.264 专属文件夹，不包含 `src\` 里已经提供的编解码单元，也不包含 `Z.DrawEngine.H264.pas` 等已废弃的显示桥；它们不在本仓库范围内。

## 编译时怎么设置

只需要把两个目录同时加入**单元搜索路径**：

- Lazarus：工程的 `OtherUnitFiles` 设为 `..;..\..\src;..\..\dep`（以 `demo\` 下各工程相对路径为例）；仓库内 `.lpi` 已由 `pmmake` 生成并包含这三项。
- FPC 命令行：`-Fu<仓库>\src -Fu<仓库>\dep`（若路径在同一盘符/本机目录下，按编译器要求使用普通路径）。
- Delphi：把 `src` 与 `dep` 加入工程 `Search Path` 或全局 Library Path（`-U`）。

不需要额外的 include 搜索路径：`src\` 中的 include 指令已统一写为 `{$I ..\dep\Z.Define.inc}` 与 `{$I H264.Platform.inc}`，`dep\` 中的单元写 `{$I Z.Define.inc}`，两者都按“当前源文件所在目录”相对解析。`MemoryRaster_DefaultFont.RES` 与 `Z.MD5_*.obj` 位于 `dep\` 目录内，由 `{$RESOURCE}` / `{$L}` 按配合源码的搜索规则定位，不需要复制到输出目录。

`src\H264.Platform.inc` 只在 Win64 x64 目标定义 `H264_X64_SIMD`，其余目标自动使用纯 Pascal 路径；也可以命令行定义 `H264_PURE_PASCAL` 强制走纯 Pascal 实现。`dep\` 中的 `Z.Define.inc` 已经为 FPC 3.2.2 与 Delphi 13 做过跨编译器宏适配；修改它前请先确认不会破坏 `Z.Core` 与光栅库的条件编译分支。

## 维护约定

- `dep\` 是依赖闭包快照，不是 Z 系主库的开发入口；升级 Z 系基础或光栅库时，从 Z 母体重新计算闭包并整体替换本目录，不在此处单独改单个单元的逻辑。
- `dep\` 内单元的版权与许可证随 Z 系主库（作者：老张 / PassByYou888）；本仓库整体按根目录 `LICENSE` 的 GPL-3.0-or-later 分发。
- 本目录的文件清单来自实际编译引用；如果新增了 `src\` 单元并引入新的 Z 系单元，需要同步把对应 `.pas` / `.inc` / 资源补进 `dep\` 并重新跑一次全量 `pmmake` 编译。