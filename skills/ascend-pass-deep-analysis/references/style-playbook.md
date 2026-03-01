# Style Playbook (Only 5 LLVM Articles)

本文件是本 skill 唯一风格来源，且仅来自以下 5 篇文章。

## Source List

- A1: https://www.cnblogs.com/Five100Miles/p/12822190.html
- A2: https://www.cnblogs.com/Five100Miles/p/12824942.html
- A3: https://www.cnblogs.com/Five100Miles/p/12840216.html
- A4: https://www.cnblogs.com/Five100Miles/p/12865995.html
- A5: https://www.cnblogs.com/Five100Miles/p/12903057.html

## Extracted Style Rules

### R1. 先给问题背景，再给技术路径
- 写作顺序先交代“要解决什么问题”，再进入实现机制与源码路径。
- 证据来源：A1, A2, A3, A4, A5

### R2. 使用分层标题推进叙事
- 一级章节定义阶段目标，二级/三级章节拆函数、结构体、流程节点。
- 标题通常从“框架/总体”逐步收敛到“函数细节”。
- 证据来源：A1, A2, A3, A4, A5

### R3. 机制说明和代码证据紧邻出现
- 解释机制后紧跟关键源码位置，避免只有抽象描述。
- 建议每段落都能回溯到 `file:line`。
- 证据来源：A2, A3, A4, A5

### R4. 阶段性流程化表达
- 把复杂过程拆为阶段：入口、构建、匹配、选择、收尾。
- 每个阶段解释输入、动作、输出。
- 证据来源：A1, A2, A3, A4

### R5. 强调关键决策点与分支
- 明确何时进入某条分支、何时失败回退、何时继续向下游。
- 证据来源：A2, A3, A4, A5

### R6. 在结尾给出“问题与改进”
- 收尾不只复述结论，应补“当前实现风险/遗留问题/可执行优化”。
- 证据来源：A3, A4, A5

### R7. 用工程视角组织细节
- 重点覆盖调用链、关键数据结构、函数协作关系，而非泛泛概念解释。
- 证据来源：A1, A2, A3, A4, A5

## Forbidden Sources

- 除 A1~A5 外的任何博客、教程、历史分析稿。
- 仓库内已有分析文档作为风格模板。

## Usage

1. 先按本文件确定报告语气、章节节奏与证据密度。
2. 再按 `report-schema.md` 输出固定结构。
3. 再按 `diagram-patterns.md` 配图。
