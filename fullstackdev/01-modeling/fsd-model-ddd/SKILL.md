---
name: fsd-model-ddd
description: DDD 领域建模全流程六步法——需求收敛(scope)→子域分类(subdomains)→事件风暴(discover)→聚合设计(aggregates)→限界上下文(contexts)→上下文映射(context-map)。Use when 用户要做领域建模/DDD 建模/划分领域边界/设计聚合根/跑事件风暴/划限界上下文/画上下文映射，或从模糊需求推进到可编码的领域模型。触发词：DDD、领域建模、事件风暴、聚合、值对象、限界上下文、上下文映射、子域、核心域。不适用：已有成熟模型只做编码（直接 dev-* skill）；纯架构分层问题（用 fsd-arch-hexagonal）。
---

# fsd-model-ddd —— DDD 领域建模六步法

> English version: [SKILL.en.md](SKILL.en.md)

六步是一条流水线，也是六个可单点进入的章节。**按用户意图定位到某一步，读对应 references 文件执行；全流程则按序推进，每步产物是下一步的输入。**

## 步骤路由表

| 步 | 用户想要 | 读 | 产物（交接物） |
|----|---------|-----|--------------|
| 1 | 把模糊需求收敛成建模输入 | [references/01-scope.md](references/01-scope.md) | 问题陈述 / 目标·非目标 / 约束 / 术语种子 / 风险清单 |
| 2 | 盘点业务能力、分类子域（Core/Supporting/Generic） | [references/02-subdomains.md](references/02-subdomains.md) | 子域盘点表 + 核心域声明 + 所有权建议 |
| 3 | 跑事件风暴/领域故事，发现领域事实 | [references/03-discover.md](references/03-discover.md) | 事件流 + 命令/事件候选 + 热点与歧义清单 |
| 4 | 设计聚合边界（聚合根/实体/值对象/事务边界） | [references/04-aggregates.md](references/04-aggregates.md) | 聚合设计 + 不变量清单 + 跨聚合一致性策略 |
| 5 | 划限界上下文、建通用语言 | [references/05-contexts.md](references/05-contexts.md) | 上下文边界 + 词汇表 + 团队所有权 + 边界 ADR |
| 6 | 映射上下文间关系与集成策略 | [references/06-context-map.md](references/06-context-map.md) | 上下文映射 + 模式选择 + 契约所有权 + 版本策略 |

英文版正文在 [references/en/](references/en/)，与中文版一一对应。

## 推进规则

- **顺序是默认不是牢笼**：用户带着现成产物来（如已有事件流），从对应步直接入场，不重做前序
- **步骤间互为回溯**：aggregates(4) 与 contexts(5) 可并行，发现矛盾时互相回溯修正
- **每步产物要落盘**：写进工程的 CLAUDE.md/设计文档，供下游 fsd-arch-java-gates（门禁档位）、fsd-arch-hexagonal（分包）消费
- 全流程编排（建模只是 P1 阶段）走 [fsd](../..) 根路由

## 卡口

- 第 1 步的产物必须经用户确认才进第 2 步（人工 gate，不静默推进）
- 聚合不变量必须能逐条陈述，说不清 = 第 4 步没做完
- 上下文映射出现环 = 第 6 步没做完
