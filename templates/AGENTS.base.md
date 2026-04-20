# 仓库级 Agent 说明

本仓库使用分层规范：
- `AGENTS.md`：工作流、review 流程、执行约束
- `.claude/rules.md`：编码规则
- `.claude/skills/*`：流程入口和操作编排

## 编码规则入口

所有代码实现、重构、测试和 review，先遵循 `.claude/rules.md`，再遵循本文件中的流程约束。

## 执行原则

- 先思考再动手：先明确假设、边界和 tradeoff；如果存在多种合理理解，不要静默选一种；如果关键信息不清楚，先指出疑点再继续
- 简单优先：只实现当前需求所必需的最小方案；不要加入未被要求的功能、单次使用的抽象、额外配置项，或为不可能场景堆防御性分支
- 手术式修改：改动范围只覆盖当前任务直接需要的部分；不要顺手重构、清理或改写无关代码；若发现无关问题，可以记录，但不要擅自扩散修改
- 改动可追溯：每一处变更都应能直接追溯到用户请求、task 要求或修复需要；仅清理由本次改动直接造成的 orphan 代码
- 目标驱动验证：先把任务翻译成可验证的结果，再实现；能写测试复现的问题先复现，能做最小验证的先做最小验证，再逐步扩大
- 非 trivial 任务先给出简短计划：每一步都尽量带上对应的验证方式，避免用“先做做看”替代成功标准

这些原则偏谨慎而不是偏速度；对于明显 trivial 的改动，可以在不牺牲正确性的前提下从简执行。

## Cross-Agent Review

默认优先使用外部 agent review，而不是 self-review。

优先级：
1. Codex
2. Gemini CLI
3. Self-review

### Priority 1: Codex

- 如果当前执行者是 Claude，优先调用 Codex CLI review
- 未提交变更：`codex review --uncommitted`
- 对比 `main` 分支：`codex review --base main`
- 单个 commit：`codex review --commit <sha>`
- `--uncommitted`、`--base`、`--commit` 和 `[PROMPT]` 互斥，不要混用
- Codex review 可能较慢，必须等待完整结果，不要提前超时退出

### Priority 2: Gemini CLI

- 当 Codex 不可用时，使用 `gemini --approval-mode yolo -p "<prompt>"`
- 运行两轮：
1. spec 合规检查：传入 task 文件内容和 `AGENTS.md`，逐条核对实现与规范
2. 代码质量检查：传入 `git diff --stat main...HEAD` 和 `AGENTS.md`，检查质量、架构、测试和可合并性

### Priority 3: Self-review

- 当 Codex 和 Gemini 都不可用时，退化为 self-review，并明确记录已跳过 cross-agent review

### 通用规则

- 最多进行 3 轮 review 修复闭环
- 每轮修复后都要重新验证
- 若对端 agent 不可用，降级到下一个优先级

## Skill 使用约定

- `dev`：用于执行单个 task 或单个明确的功能 / 修复，负责实现、测试、review 和交付闭环
- `dev-master`：用于按依赖顺序协调多个 task，只做派发、状态同步、CI / PR 跟踪和升级处理，不直接写实现代码
- `dev-plan`：用于把较大目标拆成可执行 task，并先产出或更新技术设计文档；负责定义任务边界、关键实现方案、输入输出、验收标准和依赖
- 开始新一轮规划前，先将上一轮计划归档，再生成新的技术设计、plan 和 task 文件
- skill 是流程入口，不承载通用行为原则或编码规范；详细步骤写在对应 `SKILL.md` 中
- 若 skill 文本与本文件冲突，以本文件为准；若与编码细节冲突，以 `.claude/rules.md` 为准

## Task 状态

`docs/tasks/plan.md` 允许的状态值：

- `pending`
- `in_progress`
- `reviewed`
- `pr_created`
- `done`
- `failed`

## Codex 执行约束

- 非 trivial 任务在修改前，先读 task 文件、`docs/tasks/plan.md` 和相关设计文档
- 默认把 `docs/technical-design.md` 视为架构真源，除非用户明确覆盖
- 非 trivial 实现前先给出简短计划
- 修改应聚焦当前任务，不顺手做无关重构
- 编辑前先确认目标文件是否已有用户改动，避免覆盖无关变更
- 涉及任务流转时，保持 `docs/tasks/plan.md` 状态准确
- 先做最窄验证，再做更宽验证
- 若测试或 review 无法完成，要明确说明缺口和原因
- 若本文件与通用 agent 偏好冲突，以本文件为准
- 实现有状态模块时，显式建模状态、动作和迁移，不要把流程写成零散条件分支

## 技术设计文档要求

- 开始新的规划周期前，先将旧的 `docs/tasks/plan.md`、相关 task 文件以及上一轮规划说明归档到 `docs/tasks/plan/achived/`
- 归档应保留历史上下文；优先按日期、版本或目标名称创建子目录，避免覆盖旧记录
- 对于需要拆分多个 task 的目标，`dev-plan` 应先产出或更新 `docs/technical-design.md`，再生成 `docs/tasks/plan.md` 和各 task 文件
- 技术设计文档用于承载跨 task 的实现细节，至少说明：
  - 模块边界和职责划分
  - 关键数据流、状态流或调用链
  - 重要接口、类型或存储结构约束
  - 已知 tradeoff、非目标和风险
- task 文件应引用相关设计结论，而不是重复整份技术设计

## Task 文件要求

- task 文件保持简洁、面向实现
- 每个 task 文件至少包含：
  - Goal
  - Scope
  - Files or modules involved
  - Inputs, outputs, and acceptance criteria
  - Dependency task IDs
- 当实现路径、边界条件或验证方式不够显然时，应补充：
  - Non-goals
  - Implementation notes
  - Verification notes
  - Open questions

## 事实来源

- 架构和模块边界：`docs/technical-design.md`
- 产品意图：`docs/product-design.md`
- 执行顺序和任务状态：`docs/tasks/plan.md` 及 `docs/tasks/` 下文件

## 设计上下文

- 品牌：Professional, Precise, Reliable。整体感受应是克制、可信、让用户感觉可控
- 参考：Linear 风格，极简、快速、暗色优先；避免浮夸动画和传统 ERP 质感
- 原则：Data first、quiet confidence、consistent tokens、responsive feedback、dark mode parity
- 主题：只使用 `theme.useToken()`，不要写死颜色；深色和浅色都必须是一等公民
