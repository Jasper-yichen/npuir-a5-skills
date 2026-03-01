# npuir-a5-skills

[中文](./README.md)

A reusable Codex Skills repository focused on NPU IR A5 source code reading and analysis.

## Project Goals

- Build installable skills for NPU IR A5 source code analysis.
- Reduce the onboarding cost for A5 source exploration and knowledge reuse.
- Standardize analysis workflows into reproducible documentation outputs.

## Upstream Repository

This repository is built around the Ascend NPU IR development codebase, integrated as a submodule:

- NPU IR upstream repository: [AscendNPU-IR-Dev](https://gitcode.com/Ascend/AscendNPU-IR-Dev)

## Repository Layout

```text
.
├── skills/
├── third_party/
│   └── npuir/
├── docs/
│   └── how-to-use/
└── demo/
```

- `skills/`: installable and reusable skill packages.
- `third_party/npuir/`: upstream NPU IR source submodule.
- `docs/how-to-use/`: skill usage guides and documentation.
- `demo/`: generated outputs and usage showcases.

## Quick Start

```bash
git clone git@github.com:Jasper-yichen/npuir-a5-skills.git
cd npuir-a5-skills
git submodule add git@gitcode.com:Ascend/AscendNPU-IR-Dev.git third_party/npuir
git submodule update --init --recursive
git submodule update --remote --recursive
```

## How to Use Skills

Each skill is expected to follow this minimal structure:

- Required: `SKILL.md` (entrypoint and usage definition)
- Optional: `scripts/`, `assets/`, `references/`

Place skills under `skills/`, then distribute/install them into your local Codex skills directory as needed.

## Demo Convention

Recommended demo organization:

- Folder naming: `demo/YYYY-MM-DD-topic/`
- Suggested content: input context, execution summary, generated docs/screenshots, key conclusions

## Notes

- License: `TBD`
- This repository is intended for source reading and analysis assistance. For authoritative implementation details, refer to the upstream repository and official docs.
