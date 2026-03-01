# npuir-a5-skills

[English](./README_EN.md)

用于 NPU IR A5 源码阅读与分析的可复用 Codex Skills 仓库。

## 项目目标

- 沉淀面向 NPU IR A5 源码阅读的可安装 Skills。
- 降低 A5 源码分析和知识复用门槛。
- 将分析过程标准化为可复现的文档产出。

## 上游仓库

本仓库围绕 Ascend NPU IR 开发仓进行技能构建，源码通过子模块方式接入：

- NPU IR 上游仓库：[AscendNPU-IR-Dev](https://gitcode.com/Ascend/AscendNPU-IR-Dev)

## 仓库结构

```text
.
├── skills/
├── third_party/
│   └── npuir/
├── docs/
│   └── how-to-use/
└── demo/
```

- `skills/`：可安装、可复用的技能集合。
- `third_party/npuir/`：NPU IR 上游源码子模块。
- `docs/how-to-use/`：技能说明与使用指南。
- `demo/`：技能产物展示与示例。

## 快速开始

```bash
git clone git@github.com:Jasper-yichen/npuir-a5-skills.git
cd npuir-a5-skills
git submodule add git@gitcode.com:Ascend/AscendNPU-IR-Dev.git third_party/npuir
git submodule update --init --recursive
git submodule update --remote --recursive
```

## Skills 使用方式

每个 Skill 建议遵循以下最小结构约定：

- 必选：`SKILL.md`（技能入口与说明）
- 可选：`scripts/`（脚本）、`assets/`（资源）、`references/`（参考资料）

将 Skill 放入 `skills/` 后，可按需要分发并安装到本地 Codex 技能目录。

## Demo 展示规范

建议按日期和主题组织 Demo：

- 目录命名：`demo/YYYY-MM-DD-topic/`
- 内容建议：输入背景、执行步骤摘要、产出文档或截图、结论要点

## 声明

- License：`TBD`
- 本仓库用于源码阅读与分析辅助，具体实现与权威说明请以官方上游仓库与文档为准。
