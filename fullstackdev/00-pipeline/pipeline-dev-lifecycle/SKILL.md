---
name: pipeline-dev-lifecycle
description: Use when 用户要从接到需求到发布上线走完整研发流程（端到端开发/全流程/pipeline/从 0 到 1 做新项目/把需求做成上线功能/把 skill 串起来/继续推进做到一半的项目），需要跨阶段编排需求分析、领域建模、工程搭建、研发、校验、交付的完整链路。触发词：全流程、端到端、pipeline、从需求到上线、完整流程、串起来、从头做、接着做完、整个生命周期。不适用：单点任务（只修一个 bug/只评审一次代码/只写一个类/只查一条规约）直接用对应单点 skill；纯部署运维不涉及研发链路。
---

# 研发全流程 Pipeline

> 定位：这是**编排器**，不是百科。每个阶段的实质方法在对应 skill 里，本 skill 只管三件事——**顺序、交接物、门禁**。类比 CI 的 stage 编排：stage 里干什么用现成的 job，编排器只管何时跑哪个、什么算过。

## 调度总表（六阶段主线）

```
P0 需求接入 → P1 分析建模 → P2 工程奠基 → P3 研发落地 → P4 校验评审 → P5 发布上线
  scope        subdomains     hexagonal      tdd 先行      self-review    api-doc
               discover       java/fe-gates  dev-*         code-reviewer  docker×2
               aggregates     （门禁立轨道） test-*        diagnosing     （文档同步）
               contexts ∥                                （卡壳时）
               context-map
```

| 阶段 | 调用 skill（按序） | 交接物（阶段产物） | 门禁（放行判据，证据放行） |
|------|-------------------|-------------------|--------------------------|
| P0 需求接入 | model-ddd-scope | 需求收敛单：问题陈述 / 目标·非目标 / 约束 / 术语种子 / 风险清单 | 用户确认收敛单（人工 gate，不静默推进） |
| P1 分析建模 | model-ddd-subdomains → model-ddd-discover → model-ddd-aggregates ∥ model-ddd-contexts → model-ddd-context-map | 子域盘点表（核心/通用/支撑）/ 事件流+命令事件候选 / 聚合与值对象设计 / 限界上下文+通用语言 / 上下文映射 | 子域盘点表已登记进工程 CLAUDE.md『子域盘点』节；聚合不变量可逐条陈述；上下文映射无环 |
| P2 工程奠基 | arch-ddd-hexagonal（架构决策）→ arch-java-quality-gates（后端）/ arch-frontend-quality-gates（前端，全栈两条线都走） | 多模块骨架 + 12 门禁配置 + CLAUDE.md/README | 后端 `mvn clean verify` / 前端 `npm run verify` 全绿贴输出 + 各门禁阴性探针咬人（两 gates skill 自带铁律） |
| P3 研发落地 | test-tdd（每个 slice 的默认节奏）→ 按需取 dev-* 规约库 + test-junit-mockito-patterns（Java 线）/ frontend-vue3·vue-router·pinia（前端线） | 业务代码 + 单测/集成测试 | 每个 slice 先红后绿；verify 持续全绿（门禁失败当站修，不顺延） |
| P4 校验评审 | qa-self-review（提交前自查）→ qa-ddd-code-reviewer（DDD 专项评审）→ 卡壳时 qa-diagnosing-bugs；测试策略补强用 test-ddd-strategist | 自评审三档结论 + DDD 评审报告（含 5 维评分）+ 修复记录 | 评审无未闭环 P0/P1 项；豁免项已登记理由；修复走 TDD 回环 |
| P5 发布上线 | delivery-api-doc-generator → delivery-docker-basics（概念）/ delivery-docker-compose（多容器编排） | API 文档（证据背书）+ 部署物 + CLAUDE.md/README 同步 | 全量 verify 复跑全绿 + 发布物可构建 + 文档内命令逐一复跑过 |

## 各阶段执行要点

**P0**：入场=用户原始需求（一句话或 PRD 皆可）。收敛单是后面一切的锚——非目标尤其重要，它是砍需求的依据。跳过条件：需求已自带明确验收标准（直接进 P1）。

**P1**：subdomains 的盘点表直接喂给 P2 的 gates 模板（核心域抬门禁档位、通用域收敛为 Gateway）；aggregates 与 contexts 可并行，两者互为回溯目标（一个 skill 的"回溯触发"就是另一个的入口）。跳过条件：已有成熟领域模型（沿用，只走 P2）。

**P2**：先架构决策（hexagonal）再门禁落地（gates）——门禁是 P3 的安全网，**轨道先于列车**。gates 的三模式自动判定（新建/迁移/迭代），迁移模式基线起步渐进收紧。跳过条件：已有门禁体系（走 gates 迭代模式增量）。

**P3**：TDD 不是可选项——test-tdd 的红绿循环是每个 slice 的默认节奏。dev-* 13 个规约库按需取用（工具库选型争议问 dev-hutool-patterns 的选型矩阵）；前后端双线可并行，共享 P1 的模型语义。卡壳 30 分钟不前进 → 提前拉 qa-diagnosing-bugs，不要硬耗。

**P4**：顺序即优先级——先自查（成本最低）再专项评审（深度最高）再排障（只在卡壳时）。评审发现的问题走 P3 的 TDD 回环修复，修完回 P4 复核，**不带病进 P5**。

**P5**：文档与部署物同交付——CLAUDE.md/README 不同步 = 交付不完整（gates 铁律的延伸）。发布后观察期发现的问题按单点任务处理，不重启 pipeline。

## 调用方式（双模式）

- **已安装**：Skill 工具按 name 加载（上表 name 即 frontmatter name）
- **未安装**：Read 文件 `D:\Workspace\server\skills\fullstackdev\<阶段目录>\<name>\SKILL.md`（相对本 skill 为 `../<阶段目录>/<name>/SKILL.md`，阶段目录见各 skill 的路径前缀 01-modeling~08-toolkit）——skill 是知识载体，读文件同样生效
- 一次推进一个阶段；阶段内可并行（P1 的 aggregates∥contexts、P3 的前后端双线）

## 断点续跑（入场判定）

按已有交接物反推当前阶段，从断点继续，不重做已完成阶段：

| 已有产物 | 入场点 |
|---------|--------|
| 只有原始需求 | P0 |
| 需求收敛单已有 | P1 |
| 领域模型全套已有 | P2 |
| 骨架+门禁全绿 | P3 |
| 代码完成未评审 | P4 |
| 评审通过未发布 | P5 |

**禁止跳门禁往前赶**：P2 的门禁是 P3 的安全网，P3 裸写代码 = 返工成本指数上升；P4 未过就发布 = 把缺陷从修复成本档搬进事故成本档。

## 全程铁律（继承自 arch-*-quality-gates，降门禁 = 停线）

1. **TDD 先行**从 P3 起强制：没有失败测试护体的业务代码不入库
2. **门禁不降级**：版本实证 / 假门禁四问 / 阴性探针 / 规范机器化 / 闭环要证据——五条铁律在 P2 落地后贯穿 P3~P5
3. **证据放行**：阶段门禁看命令输出与文档链接，"差不多了"不是证据
4. **pipeline 是默认路径不是牢笼**：用户随时可叫停或单点插入（如只要评审）；单点任务别硬走全流程

## Pipeline 状态表（每阶段结束更新，交付时随结果输出）

```
┌──────┬──────────┬────────────────────────────┐
│ 阶段 │ 状态     │ 证据                        │
├──────┼──────────┼────────────────────────────┤
│ P0   │ ✅/⏳/⬜ │ 需求收敛单 + 用户确认记录    │
│ P1   │          │ 子域盘点表 / 聚合设计 / 映射 │
│ P2   │          │ verify 全绿输出 / 探针咬人   │
│ P3   │          │ slice 红绿记录 / verify 输出 │
│ P4   │          │ 自评审三档 + 评审报告        │
│ P5   │          │ API 文档 + 部署物 + 文档复跑 │
└──────┴──────────┴────────────────────────────┘
```

## 为什么这样串（设计依据）

- **时序轴同构**：六阶段与 fullstackdev 的阶段目录（01-modeling→06-delivery）同一根时间轴，pipeline 是目录结构的运行时形态——skill 归位看"什么时候用"，编排同理
- **上下游咬合**：P1 的产物是 P2 的机器守护输入（子域盘点表→CLAUDE.md 门禁档位；DDD 分层→ArchUnit 规则）——交接物不是文档仪式，是下一段的原料
- **校验环前置**：P4 在 P3 后 P5 前——评审发现走 TDD 回环修复，把缺陷留在修复成本档，不带病发布
