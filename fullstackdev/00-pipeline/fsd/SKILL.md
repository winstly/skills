---
name: fsd
description: fullstackdev 家族根路由与全流程编排器。Use when 用户说了 fsd/全流程/pipeline/端到端/从需求到上线/从 0 到 1 做新项目/接着做完做到一半的项目，需要跨阶段编排建模、奠基、研发、校验、交付；或用户的诉求属于本家族但没有更具体的 fsd-* skill 匹配。触发词：fsd、全流程、端到端、pipeline、从需求到上线、串起来、从头做、接着做完、整个生命周期。不适用：单点任务（只修一个 bug/只评审一次代码/只写一个类）直接用对应 fsd-* 单点 skill；纯部署运维不涉及研发链路。
---

# fsd —— fullstackdev 家族根路由

> 定位：这是**编排器**，不是百科。每个阶段的实质方法在对应 skill 里，本 skill 只管三件事——**分流、顺序、门禁**。类比 CI 的 stage 编排：stage 里干什么用现成的 job，编排器只管何时跑哪个、什么算过。

你是 fullstackdev 家族的入口。弄清用户要什么，然后三选一：**直接回答**（问题在表里能定位）、**移交**给某个 fsd-* skill、或**按序串多个**（全流程）。

## 意图分发表

| 用户想要 | 用 |
|---------|-----|
| 从需求到上线走完整流程 / 接着做完一半的项目 | 留在本 skill，走下方六阶段调度 |
| DDD 领域建模：收敛需求/子域/事件风暴/聚合/限界上下文/上下文映射 | `fsd-model-ddd`（六步内嵌路由） |
| 六边形架构/端口适配器/DDD 分层落地 | `fsd-arch-hexagonal` |
| Java 工程质量门禁/规范化/加卡点 | `fsd-arch-java-gates` |
| 前端工程质量门禁/ESLint/规范化 | `fsd-arch-frontend-gates` |
| Java 编码规范/注释规范/阿里开发手册 | `fsd-dev-conventions` |
| Apache Commons 用法与陷阱 | `fsd-dev-commons` |
| Hutool 工具方法/选型 | `fsd-dev-hutool` |
| Jackson/JSON 序列化 | `fsd-dev-jackson` |
| Lombok 注解规则 | `fsd-dev-lombok` |
| MapStruct 对象映射 | `fsd-dev-mapstruct` |
| MySQL/MyBatis/MyBatis-Plus/写 SQL | `fsd-dev-persistence` |
| OkHttp/HTTP 客户端 | `fsd-dev-okhttp` |
| Redis/Redisson/缓存/分布式锁 | `fsd-dev-redis` |
| Sa-Token/登录鉴权 | `fsd-dev-sa-token` |
| TDD/单元测试/JUnit/Mockito | `fsd-test-tdd` |
| DDD 分层测试策略 | `fsd-test-ddd-strategist` |
| DDD 代码审查/反模式检测 | `fsd-qa-ddd-reviewer` |
| 提交前 git diff 自查 | `fsd-qa-self-review` |
| 疑难 bug/性能回退诊断 | `fsd-qa-diagnosing-bugs` |
| 生成/同步 API 文档 | `fsd-delivery-api-doc` |
| Docker/compose/容器化 | `fsd-delivery-docker` |
| Vue 3/组件/路由/Pinia 状态 | `fsd-frontend-vue` |
| 代码结构/调用链/变更影响分析 | `fsd-tool-codegraph` |
| Maven 依赖检索/版本查证 | `fsd-tool-maven-search` |

## 护栏

- **歧义报名字问**：请求能匹配表里多行时，列出候选让用户选，不猜
- **缺 skill 停下来报**：目标 skill 不可用时停在该步，告知用户缺哪个；除非用户明确要替代方案，禁止用别的流程顶替
- **多步串行移交**："先做 X 再做 Y"类请求，一次一个 skill，前一个完成才进下一个；某步需要用户输入就停，说清剩余步骤

## 调度总表（六阶段主线）

```
P0 需求接入 → P1 分析建模 → P2 工程奠基 → P3 研发落地 → P4 校验评审 → P5 发布上线
  model-ddd     model-ddd    arch-hexagonal tdd 先行     self-review    api-doc
  第1步 scope   第2~6步      arch-*-gates   dev-*        ddd-reviewer   docker
                             （门禁立轨道）              diagnosing     （文档同步）
```

| 阶段 | 调用 skill（按序） | 交接物（阶段产物） | 门禁（放行判据，证据放行） |
|------|-------------------|-------------------|--------------------------|
| P0 需求接入 | fsd-model-ddd 第 1 步（scope） | 需求收敛单：问题陈述 / 目标·非目标 / 约束 / 术语种子 / 风险清单 | 用户确认收敛单（人工 gate，不静默推进） |
| P1 分析建模 | fsd-model-ddd 第 2~6 步（subdomains → discover → aggregates ∥ contexts → context-map） | 子域盘点表 / 事件流+命令事件候选 / 聚合与值对象设计 / 限界上下文+通用语言 / 上下文映射 | 子域盘点表已登记进工程 CLAUDE.md『子域盘点』节；聚合不变量可逐条陈述；上下文映射无环 |
| P2 工程奠基 | fsd-arch-hexagonal（架构决策）→ fsd-arch-java-gates（后端）/ fsd-arch-frontend-gates（前端，全栈两条线都走） | 多模块骨架 + 12 门禁配置 + CLAUDE.md/README | 后端 `mvn clean verify` / 前端 `npm run verify` 全绿贴输出 + 各门禁阴性探针咬人（两 gates skill 自带铁律） |
| P3 研发落地 | fsd-test-tdd（每个 slice 的默认节奏，Java 线弹药在其 junit-mockito 子库）→ 按需取 fsd-dev-* 规约库 / fsd-frontend-vue（前端线） | 业务代码 + 单测/集成测试 | 每个 slice 先红后绿；verify 持续全绿（门禁失败当站修，不顺延） |
| P4 校验评审 | fsd-qa-self-review（提交前自查）→ fsd-qa-ddd-reviewer（DDD 专项评审）→ 卡壳时 fsd-qa-diagnosing-bugs；测试策略补强用 fsd-test-ddd-strategist | 自评审三档结论 + DDD 评审报告（含 5 维评分）+ 修复记录 | 评审无未闭环 P0/P1 项；豁免项已登记理由；修复走 TDD 回环 |
| P5 发布上线 | fsd-delivery-api-doc → fsd-delivery-docker（basics 概念 / compose 编排两层） | API 文档（证据背书）+ 部署物 + CLAUDE.md/README 同步 | 全量 verify 复跑全绿 + 发布物可构建 + 文档内命令逐一复跑过 |

## 各阶段执行要点

**P0**：入场=用户原始需求（一句话或 PRD 皆可）。收敛单是后面一切的锚——非目标尤其重要，它是砍需求的依据。跳过条件：需求已自带明确验收标准（直接进 P1）。

**P1**：子域盘点表直接喂给 P2 的 gates 模板（核心域抬门禁档位、通用域收敛为 Gateway）；aggregates 与 contexts 两步可并行，互为回溯目标。跳过条件：已有成熟领域模型（沿用，只走 P2）。

**P2**：先架构决策（hexagonal）再门禁落地（gates）——门禁是 P3 的安全网，**轨道先于列车**。gates 的三模式自动判定（新建/迁移/迭代），迁移模式基线起步渐进收紧。跳过条件：已有门禁体系（走 gates 迭代模式增量）。

**P3**：TDD 不是可选项——fsd-test-tdd 的红绿循环是每个 slice 的默认节奏。fsd-dev-* 规约库按需取用（工具库选型争议问 fsd-dev-hutool 的选型矩阵）；前后端双线可并行，共享 P1 的模型语义。卡壳 30 分钟不前进 → 提前拉 fsd-qa-diagnosing-bugs，不要硬耗。

**P4**：顺序即优先级——先自查（成本最低）再专项评审（深度最高）再排障（只在卡壳时）。评审发现的问题走 P3 的 TDD 回环修复，修完回 P4 复核，**不带病进 P5**。

**P5**：文档与部署物同交付——CLAUDE.md/README 不同步 = 交付不完整（gates 铁律的延伸）。发布后观察期发现的问题按单点任务处理，不重启 pipeline。

## 调用方式（双模式）

- **已安装**：Skill 工具按 name 加载（分发表里的 name 即 frontmatter name）
- **未安装**：Read 文件 `fullstackdev/<阶段目录>/<name>/SKILL.md`（相对本 skill 为 `../../<阶段目录>/<name>/SKILL.md`，阶段目录 01-modeling~08-toolkit）——skill 是知识载体，读文件同样生效；合并型 skill（model-ddd/dev-conventions/dev-persistence/test-tdd/delivery-docker/frontend-vue）的子章节在其 references/ 或子目录 GUIDE.md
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

## 全程铁律（继承自 fsd-arch-*-gates，降门禁 = 停线）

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
