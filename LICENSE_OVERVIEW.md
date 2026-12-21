# Z-H264 许可协议统一说明

> 适用项目：`Z-H264`（GitHub：`PassByYou888/Z-H264`）
> 规范版本：Z 系 GitHub 开源项目《许可协议统一规范》v1.0（2026-12-21）
> 整理基线：`main` 分支提交 `04d5aef`（整理前 HEAD）；本文件只汇总许可事实，不替代根 `LICENSE` 与第三方许可原文，也不构成法律意见。

## 1. 结论速览

- 项目定位：Object Pascal H.264 Baseline 编解码库（Annex-B 裸流门面 + 编解码器 + Win64 SIMD）
- 根许可：**GPL-3.0-or-later（含 Fev H.264 来源的 x64 汇编内核与编码器血缘）**
- SPDX 标识：`GPL-3.0-or-later`
- 版权归属：Copyright (C) 2026 老张（PassByYou888）；Fev H.264 部分 Copyright (c) 2013-2018 David Pethes
- 根许可全文：`LICENSE`（GPL-3.0-or-later 全文与 Fev 署名说明）
- 第三方材料登记：无独立 `THIRD_PARTY_NOTICES.md` 或 `LICENSES/`；第三方组件在 README 许可段列明
- 许可结构：GPL-3.0-or-later 主许可 + Fev H.264 汇编/编码器血缘 + `dep/` 多第三方组件原许可
- 商业分发关注度：**高**。GPL 义务叠加 Fev 来源；第三方组件仅有 README 声明、无许可全文目录；含旧 AES/Int128 来源与未决 Serpent；H.264 专利需自行评估。

## 2. 原创部分与许可范围

仓库的原创代码、demo 与文档由老张编写或整理，按 GPL-3.0-or-later 发布；`src` 中的 x64 汇编内核与编码器保留了 Fev H.264 的版权与许可声明，属于 GPLv3-or-later 来源，不能整体改为 MIT 等宽松许可。

## 3. 第三方组件与派生来源

- Fev H.264（Copyright (c) 2013-2018 David Pethes，GPLv3-or-later）：`frame_x64.asm`、`intra_pred_x64.asm`、`motion_comp_x64.asm`、`pixel_x64.asm`、`x64inc.asm` 文件头注明源自 Fev H.264；编码器保留 `fev_malloc` / `fev_free` 等移植痕迹。
- `dep/` 图形与图像：AGG 2.4 / AggPasMod（AGG 2.4 Public License）、IJG JPEG（IJG License，Thomas G. Lane）、pascal_jls（MIT）、CharLS 参考（BSD-3-Clause）、libwebp 派生（BSD-3-Clause，Google）。
- `dep/` 基础组件：JsonDataObjects（MIT，Andreas Hausladen）、mbed TLS Blowfish（Apache-2.0，ARM Limited）、MD5 汇编（Peter Sawatzki / Maxim Masiutin，MPL-2.0 或 LGPL-3.0-or-later）、Serpent 参考实现（上游未附明确许可）、Google Snappy 算法实现（BSD-3-Clause）。
- `Z.AES.pas` 与 `Z.Int128.pas` 仍带有 EldoS / Alexander Ionov 与 eStreamSoftware/delphi-int128 的历史来源注释，应按原归属保留并复核其许可。

## 4. 非代码资产、预编译产物与外部依赖

- demos 的 GIF/截图与测试码流为仓库内样例；内嵌默认位图字体等资源归属需按母体说明。
- Win64 x64 汇编内核与 `.obj` 预编译目标文件随仓提供，属于 GPLv3 来源。

## 5. 专利、标准与名称

- H.264/AVC 标准涉及独立专利许可体系（Via LA 等）；GPL 只涉及版权，不授予专利许可。
- 商业分发 H.264 编解码器（尤其硬件、应用商店、移动端）前需自行做专利许可评估。

## 6. 分发义务与使用前自评

- 分发源码或二进制前：保留 `LICENSE`、版权声明与源文件头归属；本仓库目前没有独立 `THIRD_PARTY_NOTICES.md` 或 `LICENSES/`，正式分发前须按第 7 节补齐第三方声明与全文。如项目为 GPL 许可，须按 GPLv3 提供对应源码并沿用同一许可。
- 修改第三方文件时：保留原版权头与许可声明，并注明修改内容与日期。
- 商业分发、闭源集成、应用商店或硬件内置前：逐项核对第 3、4、5 节的第三方条款与专利状态；GPL 项目不得把衍生作品改为闭源专有许可。
- 不接受任一残余风险时：先替换相关组件或取得授权，否则不要使用或分发。

## 7. 残余风险与待办

- `Z.AES.pas` 与 `Z.Int128.pas` 旧来源注释未清理；Serpent 许可未决。
- 第三方组件只在 README 声明，无 `THIRD_PARTY_NOTICES.md` 与 `LICENSES/` 全文目录；正式分发前须补齐 AGG、IJG、libwebp、pascal_jls、CharLS、JsonDataObjects、Blowfish、MD5、Snappy 等许可原文与归属。
- Fev H.264 血缘使整体必须保持 GPLv3-or-later；任何 MIT 版本都必须先移除相关汇编内核与编码器代码（本仓库未做剥离）。
- 本次导出的仓库快照未用 Delphi 13 `dcc64` 单独复测；非 Win64/ARM/移动端纯 Pascal 路径未实测。

## 8. 维护规则

- 根 `LICENSE` 是根许可的唯一权威文本；本文件只做汇总，冲突时以根许可与第三方原文为准。
- 新增或升级第三方代码、资源、预编译产物时，同步更新 `THIRD_PARTY_NOTICES.md`、`LICENSES/`、源文件头与本文件。
- 第三方许可不得被根许可覆盖或重写；不得删除上游版权头与许可文本。
- 修改本文件须更新整理日期与基线提交。

## 9. 声明

本文件不构成法律意见，不提供专利 FTO 分析，也不构成权利无瑕疵担保。采用前请按自身使用场景核对全部许可原文；有商业或合规疑问时咨询专业律师。
