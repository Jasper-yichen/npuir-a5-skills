# Diagram Patterns (Derived From style-playbook.md Only)

本文件只根据 A1~A5 的叙事节奏抽象图示模板。

## Pattern 1: 主流程图

用途：展示入口、分支、回退、退出。

```mermaid
flowchart TD
  A[入口函数] --> B{命中条件?}
  B -->|否| X[短路退出]
  B -->|是| C[主处理链]
  C --> D{成功?}
  D -->|否| E[回退/降级]
  D -->|是| F[提交结果]
  F --> G[结束]
```

## Pattern 2: 关键时序图

用途：展示 Driver/Pass/Rewrite/Degrade 等协作关系。

```mermaid
sequenceDiagram
  participant D as Driver
  participant P as PassEntry
  participant R as Rewrite
  participant G as Degrade

  D->>P: run
  P->>R: apply core rewrite
  R-->>P: success/failure
  P->>G: fallback when failed
  P-->>D: return result
```

## Pattern 3: 分支决策图

用途：强调策略选择与门控条件。

```mermaid
flowchart LR
  A[输入状态] --> B{条件1}
  B -->|true| C[路径1]
  B -->|false| D{条件2}
  D -->|true| E[路径2]
  D -->|false| F[默认路径]
```

## 图示规则

1. 每个主章节至少一图。
2. 图中节点命名与正文函数名一致。
3. 图后紧跟 `file:line` 证据，不写无证据图。
