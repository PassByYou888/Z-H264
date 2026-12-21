# source-data — raw build and rename inputs

> Chinese version: [README.md](README.md) | English version: [README_en.md](README_en.md)

This directory keeps the exact input files used to assemble this repository from the Z-framework H.264 mother tree, for audit and reproducibility. It is a **build record**, so its files retain the original absolute paths used at build time; the repository body (root README, `llms.txt`, `dep\README*`) contains no absolute drive paths.

## Contents

- **`codebuilder\Z-H264.code_cfg`** — CodeBuilder (SourceCodeBuilderTool) export config: 4 rules export the mother H.264 directory into `src\`, the Z-framework base and raster-library closure (216 + 86 files computed from real references) into `dep\`, the Lazarus labs into `demo\`, and clean `Z.Define.inc`
- **`pascal-unit-rewriter\job.json`** — PascalRewriteModelCli `pascal-unit-rewrite/v1` job spec: 35 Unit rules renaming `Z.h264.*` in `src\` (34 `.pas` + `Z.h264.Platform.inc`) to `H264.*`; 0 Symbol rules, 0 Custom rules
- **`pascal-unit-rewriter\Z-H264.OX2`** — Workspace generated from the job spec (five streams: Define / Unit / Pattern / Custom / Cfg), viewable in the PRP GUI modeler
- **`pascal-unit-rewriter\Z-H264_Model.OX2`** — PRP execution model generated from the job spec (three streams: Unit / Pattern / Custom) for `PRP.exe -M:<model> -D:<directory>`

## Original absolute paths and rerun preconditions

- `Z-H264.code_cfg` points at mother sources `<core-lib>\h264`, `<core-lib>\Render`, `<core-lib>`, and `<demos>\h264_demo`, with destination `<repos>\Z-H264`; `job.json` sets `source_dir` to `<repos>\Z-H264`, `workspace_output` / `model_output` to `<temp>\zh264_scb\rewrite\`, `units[].source` to the pre-rename `<repos>\Z-H264\src\Z.h264.*`, and PRP output to `<repos>\Z-H264`.
- These are drive mappings of the build machine (TestHost-1): `<core-lib>` is the shared Z core library drive, `<repos>` the shared Git repository drive, `<demos>` the Lazarus/FPC demo drive. Adjust to your mounts before rerunning elsewhere.
- **Do not rerun these files against the current tree as-is**: `src\` now contains `H264.*` files and `Z.h264.*` no longer exists, so running the PRP step from `job.json` directly would fail or do nothing. The correct reproduction order is:
  1. Export into a clean directory with `codebuilder\Z-H264.code_cfg` (the 7 units in the mother `<core-lib>\h264` already use `{$I Z.h264.Platform.inc}` instead of `{$I ..\h264\Z.h264.Platform.inc}`);
  2. Regenerate or reuse the `_Model.OX2` from `pascal-unit-rewriter\job.json` and run `PRP.exe -M:<model> -D:<new repo>` on the fresh export (PRP may return exit code 1 even on success; judge by the `done.` log and outputs);
  3. Rebuild the repository with `pmmake demo\pmmake.pms --build --mode=Release` as the post-rename compile gate.
- Tool versions: CodeBuilder is SourceCodeBuilderTool (headless CLI), PascalRewriteModelCli / PRP are the 2026-12-20 builds, pmmake is Z-PasMake; files here keep their original bytes.

## Notes

- Absolute paths in `Z-H264.code_cfg` and `job.json` record where the build ran; they are not runtime requirements of the repository.
- These configs and models are distributed with the repository under GPL-3.0-or-later; the `source_dir` and path fields in `job.json` are historical and need not (and should not) be executed on an end-user machine.