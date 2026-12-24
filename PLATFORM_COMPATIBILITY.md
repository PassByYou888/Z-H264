# Z-H264 平台、编译器与兼容性统一规范

> 适用项目：`Z-H264`（GitHub：`PassByYou888/Z-H264`）
> 规范版本：Z 系 GitHub 开源项目《平台与编译器兼容性统一规范》v1.0（2026-12-21）
> 整理基线：`main` 分支提交 `04d5aef`（整理前 HEAD）；证据来自仓库 README、`docs/`、`THIRD_PARTY_NOTICES.md` 与本次文件扫描。

## 1. 规范摘要

- 项目定位：Object Pascal H.264 Baseline 编解码库（Annex-B 裸流门面 + 编解码器 + Win64 SIMD）
- 实现语言：Object Pascal + Win64 x64 汇编（FPC/ Lazarus 与 Delphi）
- 已验证平台与编译器：见第 3 节（只列仓库有记录者）。
- 源码设计或可移植目标：2 条，见第 4 节。
- 明确不支持或未实测：2 条，见第 4 节。
- 统一结论：Windows x64 上 FPC 3.2.2 3/3 编译与三台自测通过；Linux x86_64 上 FPC 3.2.2 编译通过并完成控制台编码→解码回环冒烟（LCL demo 未在 Linux 构建）；Delphi 快照未复测；其他平台未验证。

## 2. 兼容性分级图例

- L1 运行级验证：已在目标 OS/CPU 上编译并实际运行测试、演示或自测通过。
- L2 编译级验证：已在目标 OS/CPU 上编译链接通过，但未运行或仅少量运行。
- L3 源码可用、未记录实测：源码或构建脚本面向该目标，但仓库内没有可核实的构建/运行记录；对外不宣称已支持。
- L4 明确不支持/不适用：编译期拒绝、文档明确不支持或不在项目职责范围。

## 3. 已验证环境

- FPC 3.2.2（Windows x64，Lazarus Release）：`pmmake` 基线编译 3/3 通过，改名后再次编译 3/3 通过；三台 `-auto` 自测 51 / 91 / 48 全部 PASS、0 FAIL、exit 0；`pmmake` 幂等。
- Delphi 13 Win64 在母体源码上通过编译验证；本次导出的仓库快照未再单独用 `dcc64` 复测。
- FPC 3.2.2（Linux x86_64，Ubuntu 22.04.5 LTS，`fpc -Mdelphi -O1` 直接编译 `src` + `dep`，控制台冒烟程序在 `tests/linux_smoke/`，2026-12-24）：单元全量编译通过；128×96 5 帧编码→解码回环在单线程 / 固定 4 slice / 自动线程三种模式下全部通过（平均亮度误差 1.05 / 1.28 / 1.16 LSB，exit 0）。LCL GUI demo 未在 Linux 构建；x64 汇编 SIMD 内核仅 Win64 生效，Linux 走纯 Pascal 路径。

## 4. 源码设计目标、未验证平台与不支持项

源码设计或可移植目标：

- 非 Win64 / ARM / 移动端走纯 Pascal 路径，但未实测，需要自行验证。
- Win64 x64 SIMD 内核依赖 `.asm` 与 `.obj`；其他 CPU 架构没有对应 SIMD 路径。

未验证或明确不支持：

- macOS、ARM、移动端：未实测。
- Linux x86_64：库单元与控制台冒烟为 L1 运行级验证；LCL GUI demo 未在 Linux 构建。
- High profile、CABAC、B 帧、10-bit、MP4/MKV 封装与通用播放器：本库不承担这些职责，应使用 FFmpeg 或 Z-MediaKit。

## 5. 编译器、语言模式与构建链

- FPC 3.2.2（Windows x64 / Linux x86_64）与 Delphi 13（母体源码编译通过）共用同一套源码；README 未声明更早版本。
- `dep/` 带 Z 系基础与光栅库闭包；Win64 使用 x64 汇编内核。

## 6. 运行时与外部依赖

- 无外部 FFmpeg 或编解码 DLL；仅依赖 RTL 与随仓 `dep/`。
- Win64 汇编/对象文件随仓提供；非 Windows 平台没有对应汇编路径。

## 7. 兼容性边界与已知限制

- 只面向 H.264 Baseline（Annex-B 裸流）子集；不覆盖通用播放器需求。
- Windows x64（库 + 三台 LCL demo）与 Linux x86_64（库 + 控制台冒烟）已验证；macOS/ARM/移动端未验证；Delphi 快照未复测；第三方许可全文缺失。

## 8. 构建与验证入口

- 在仓库根执行 `pmmake demos\pmmake.pms` 生成工程；用 Lazarus 4.8 或 Delphi 打开工程，或 `pmmake --build-tree=... --mode=Release`。
- 把 `src` 与 `dep` 加入搜索路径即可直接使用库单元。

## 9. 复核记录与维护规则

- 本文件整理日期：2026-12-21；整理前基线提交：`04d5aef`。
- 本次整理只新增说明文档，不改动源码、工程文件或构建脚本，不把 L2/L3 结论升级为运行级验证。
- 若在目标平台完成真实运行验证，请补充：OS 与版本、CPU 架构、编译器与版本、构建命令、运行或自测结果、日期，再把相应目标从 L2/L3 上调。
- 2026-12-24：Linux x86_64 从 L3 上调为 L1（仅库单元与 `tests/linux_smoke/` 控制台冒烟）——计时改用 `{$IFDEF MSWINDOWS}QueryPerformanceCounter{$ELSE}clock_gettime(CLOCK_MONOTONIC){$ENDIF}`，CPU 拓扑与物理核数在 Linux 读 `/proc/cpuinfo`，`uses` 中 Windows 单元改为条件引用。
- 新增目标平台、编译器版本或条件编译分支时，须同步更新本文件与 README；若只记录理论可移植性，必须明确标注 L3 而非“已支持”。
