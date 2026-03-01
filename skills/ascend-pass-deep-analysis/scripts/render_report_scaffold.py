#!/usr/bin/env python3
import argparse
import datetime as dt
import os
import pathlib
import re
from typing import List


def slugify(text: str) -> str:
    text = re.sub(r"([a-z0-9])([A-Z])", r"\1-\2", text)
    text = text.lower()
    text = re.sub(r"[^a-z0-9]+", "-", text)
    return text.strip("-") or "target"


def parse_requirements(raw: str) -> List[str]:
    if not raw:
        return []
    parts = re.split(r"[;\n]+", raw)
    reqs = []
    seen = set()
    for part in parts:
        item = part.strip()
        if not item:
            continue
        if item in seen:
            continue
        seen.add(item)
        reqs.append(item)
    return reqs


def collect_evidence_lines(context_path: str) -> List[str]:
    if not context_path:
        return []
    p = pathlib.Path(context_path)
    if not p.exists():
        return []
    text = p.read_text(encoding="utf-8", errors="ignore")
    matches = re.findall(r"(/[^:\s]+):(\d+)", text)

    result = []
    seen = set()
    for file_path, line_no in matches:
        item = f"{file_path}:{line_no}"
        if item in seen:
            continue
        seen.add(item)
        result.append(item)
    return result


def pick(evidence: List[str], index: int, fallback: str) -> str:
    if not evidence:
        return fallback
    return evidence[index % len(evidence)]


def build_report(
    target: str,
    repo_path: str,
    requirements: List[str],
    evidence: List[str],
    context_preview: str,
) -> str:
    now = dt.datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    fallback = f"{repo_path}/TODO.cpp:1"
    ev = [pick(evidence, i, fallback) for i in range(24)]

    req_block = "- (none)"
    if requirements:
        req_block = "\n".join(f"- {item}" for item in requirements)

    custom_section = ""
    if requirements:
        custom_section = f"""
## 9. 定制补充章节

```mermaid
flowchart LR
  A[用户关注点] --> B[代码证据]
  B --> C[结论]
```

请围绕以下要求补充细化分析：
{req_block}

- 定制分析结论：
- 证据：{ev[20]}
- 关联代码片段：{ev[21]}
"""

    return f"""# {target} 深度源码分析报告

- 生成时间: {now}
- repo_path: {repo_path}
- target: {target}
- 风格来源: references/style-playbook.md

## 0. 用户定制要求

{req_block}

## 1. 背景与问题定义

```mermaid
flowchart LR
  P[问题] --> M[机制]
  M --> E[证据]
```

- 目标问题：
- 设计动机：
- 模块职责边界：
- 证据：{ev[0]}

## 2. 主流程图

```mermaid
flowchart TD
  A[入口函数] --> B{{命中条件?}}
  B -->|否| X[短路退出]
  B -->|是| C[主处理链]
  C --> D{{成功?}}
  D -->|否| E[回退/降级]
  D -->|是| F[提交结果]
  F --> G[结束]
```

- 入口定位与分支说明：
- 证据：{ev[1]}

## 3. 关键时序图

```mermaid
sequenceDiagram
  participant D as Driver
  participant P as PassEntry
  participant R as Rewrite
  participant G as Fallback

  D->>P: run
  P->>R: apply core rewrite
  R-->>P: success/failure
  P->>G: fallback when failed
  P-->>D: return result
```

- 关键调用链：
- 证据：{ev[2]}

## 4. 执行链覆盖索引

```mermaid
flowchart TD
  A[入口函数] --> B[主链函数]
  B --> C[失败/回退函数]
  C --> D[注册/注入点]
```

- 入口函数：
  - 证据：{ev[3]}
- 主链函数：
  - 证据：{ev[4]}
- 失败/回退函数：
  - 证据：{ev[5]}
- 注册与注入点：
  - 证据：{ev[6]}

## 5. 函数级深读（逐段）

```mermaid
flowchart TD
  A[前置条件] --> B[核心处理]
  B --> C[中间态]
  C --> D[失败回退]
  D --> E[向下游传递]
```

### 5.1 核心函数 A
- 前置条件：
  - 证据：{ev[7]}
- 核心处理：
  - 证据：{ev[8]}
- 中间态：
  - 证据：{ev[9]}
- 失败回退：
  - 证据：{ev[10]}
- 向下游传递：
  - 证据：{ev[11]}

### 5.2 核心函数 B
- 前置条件：
  - 证据：{ev[12]}
- 核心处理：
  - 证据：{ev[13]}
- 中间态：
  - 证据：{ev[14]}
- 失败回退：
  - 证据：{ev[15]}
- 向下游传递：
  - 证据：{ev[16]}

## 6. 分支与边界条件

```mermaid
flowchart LR
  A[主路径] --> B[短路路径]
  A --> C[失败路径]
  C --> D[降级路径]
```

- 主路径：
- 短路路径：
- 失败路径：
- 降级路径：
- 证据：{ev[17]}

## 7. 现状差异与风险

```mermaid
flowchart LR
  A[设计意图] --> B[当前实现]
  B --> C[差异]
  C --> D[风险]
```

- 设计与实现差异：
- 潜在风险点：
- 证据：{ev[18]}

## 8. 可执行改进建议

```mermaid
flowchart LR
  A[短期改进] --> B[中期改进]
  B --> C[验证路径]
```

- 短期改进：
- 中期改进：
- 验证方式：
- 证据：{ev[19]}
{custom_section}

## 附录：定位索引片段

```text
{context_preview}
```
"""


def main() -> None:
    parser = argparse.ArgumentParser(description="Render a markdown scaffold for pass deep analysis.")
    parser.add_argument("--target", required=True, help="Pass/module name, file name, or keyword")
    parser.add_argument("--repo", required=True, help="Absolute repository path")
    parser.add_argument("--output", help="Output markdown file path")
    parser.add_argument("--context", help="Locator output markdown file path")
    parser.add_argument("--requirements", default="", help="User custom requirements, split by ';'")
    args = parser.parse_args()

    repo_path = os.path.abspath(args.repo)
    if not os.path.isdir(repo_path):
        raise SystemExit(f"[ERROR] repo path does not exist: {repo_path}")

    ts = dt.datetime.now().strftime("%Y%m%d-%H%M")
    target_slug = slugify(args.target)

    output = args.output
    if not output:
        output = os.path.join(repo_path, "reports", f"{ts}-{target_slug}.md")

    output_path = pathlib.Path(output)
    output_path.parent.mkdir(parents=True, exist_ok=True)

    evidence = collect_evidence_lines(args.context)
    requirements = parse_requirements(args.requirements)

    context_preview = "(no context file provided)"
    if args.context and os.path.isfile(args.context):
        raw = pathlib.Path(args.context).read_text(encoding="utf-8", errors="ignore")
        context_preview = "\n".join(raw.splitlines()[:120])

    report = build_report(
        target=args.target,
        repo_path=repo_path,
        requirements=requirements,
        evidence=evidence,
        context_preview=context_preview,
    )
    output_path.write_text(report, encoding="utf-8")
    print(str(output_path))


if __name__ == "__main__":
    main()
