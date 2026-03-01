---
name: ascend-pass-deep-analysis
description: 对 Ascend NPU IR 工程中的指定关键模块或 Pass 做源码深度解析，并按用户要求生成 Markdown 报告。适用于用户提出“深度分析某个模块、某个 Pass、某段执行链、某个函数族并输出文档”的场景。输入 repo_path、target 与分析要求后，输出带 file:line 证据的中文报告并落盘。
---

# Ascend Pass Deep Analysis

## 目标

对指定模块执行“定位 -> 执行链拆解 -> 证据化论证 -> 风险与改进”的深度源码分析。  
默认输出中文 Markdown 报告，并写入 `<repo_path>/reports/`。

## 输入参数

1. `repo_path`（必填）：本地仓库绝对路径。
2. `target`（必填）：模块名、Pass 名、文件名或函数关键词。
3. `requirements`（可选）：用户额外要求，建议用分号分隔，例如：
   `关注失败回退;补充测试覆盖;只看 bishengir/lib`
4. `output_path`（可选）：报告输出路径；未提供时自动写入
   `<repo_path>/reports/<timestamp>-<target>.md`。

## Workflow

1. 读取 `references/style-playbook.md`，确定叙事风格和证据密度。
2. 运行 `scripts/locate_pass_context.sh` 收集候选文件、调用点、注册点、测试入口。
3. 运行 `scripts/render_report_scaffold.py` 生成 Markdown 骨架。
4. 依据 `references/report-schema.md` 补齐正文，依据 `references/diagram-patterns.md` 配图。
5. 在回复中给出报告摘要与输出文件路径。

## 标准命令

```bash
# 1) 定位上下文
bash scripts/locate_pass_context.sh \
  --repo <repo_path> \
  --target <target> \
  --out /tmp/pass-context.md

# 2) 生成报告骨架
python3 scripts/render_report_scaffold.py \
  --repo <repo_path> \
  --target <target> \
  --context /tmp/pass-context.md \
  --requirements "<requirements>" \
  --output <output_path_optional>
```

## 输出契约

报告主体遵循 `references/report-schema.md`。  
如用户提出额外要求，新增“用户定制要求”与“定制补充章节”。

## 质量门槛

1. 每个核心章节至少 1 条 `file:line` 证据。
2. 函数级深读必须覆盖：
   前置条件 / 核心处理 / 中间态 / 失败回退 / 向下游传递。
3. 代码摘录保持最小必要，避免大段粘贴。
4. 未定位到可靠证据时，明确标注“未确认”并列出下一步定位建议。
