# fullstackdev — Java 全栈（DDD 架构）skill 集

37 个 skill，按**研发时序**分 8 个阶段目录。分类轴心是"什么时候用它"（时序），不是"它产出什么"（产物）——例：arch-java-quality-gates 产出的是质量门禁，但使用时机是编码前的工程奠基，故归 02。

## 命名规则

`阶段前缀-原名`（安装到扁平 skills 目录后阶段信息不丢）。两处冗余修剪：`ddd-architecture-hexagonal→arch-ddd-hexagonal`、`ddd-testing-strategist→test-ddd-strategist`。与工具/库/通用词同名的 skill（tdd、mysql、docker-compose、vue3、pinia、okhttp5、sa-token、codegraph、self-review）正文引用不做批量替换，避免误伤命令与文件名。

## 阶段地图

| 目录 | 阶段 | 前缀 | skills |
|------|------|------|--------|
| 00-pipeline | 全流程编排 | pipeline- | dev-lifecycle（六阶段调度总表：需求接入→建模→奠基→研发→校验→发布，入口 skill） |
| 01-modeling | 需求与领域建模 | model- | ddd-scope / ddd-subdomains / ddd-discover / ddd-aggregates / ddd-contexts / ddd-context-map |
| 02-foundation | 架构与工程奠基 | arch- | ddd-hexagonal / java-quality-gates / frontend-quality-gates |
| 03-backend | 后端编码实现 | dev- | java-conventions / java-development-manual / commons / hutool / lombok / mapstruct / jackson / mybatis×2 / redis-redisson / okhttp5 / sa-token / mysql |
| 04-testing | 测试 | test- | tdd / junit-mockito-patterns / ddd-strategist |
| 05-review | 审查与调试 | qa- | ddd-code-reviewer / self-review / diagnosing-bugs |
| 06-delivery | 交付部署与文档 | delivery- | docker-basics / docker-compose / api-doc-generator |
| 07-frontend | 前端开发 | frontend- | vue3 / vue-router-v4 / pinia |
| 08-toolkit | 通用提效 | tool- | codegraph / maven-search |

## 主链路

全流程入口：`00-pipeline/pipeline-dev-lifecycle`（编排器——顺序/交接物/门禁，各阶段实质方法在对应 skill 里）。

```
01 建模（scope→subdomains→discover→aggregates→contexts→context-map）
→ 02 奠基（hexagonal 架构 + quality-gates 骨架与门禁，编码前立轨道）
→ 03 编码（规约 + 组件模式，全程被 02 的门禁卡）
→ 04 测试（TDD 先行，junit-mockito 弹药，ddd-strategist 策略）
→ 05 审查（ddd 审查 / 提交前自审 / 排障）
→ 06 交付（docker + API 文档）
07 前端与 08 工具横向支撑全链路
```

## 口径权威

命名/分包/编码规约/依赖方向的一切口径以 `02-foundation/arch-java-quality-gates` 的机器规则（checkstyle/PMD/ArchUnit/import-control）为准；其余 skill 是知识与方法论层。已知需对齐点：dev-java-conventions 的判空口径（Objects/Optional）以 gates 的 commons-lang3 优先规约为准。

## 未决事项

- codeguard 家族（在 ../others/）：跨语言 lint + 提交钩子 + fix，与 gates 仅在"Java lint"窄面重叠——是否入选取决于前端比重与 Codeguard 运行时
- ddd4j 整族（在 ../others/）：框架绑定技能族，若确认使用 DDD4J 框架则整套反转入选
- 原引用 ddd-model-review 的回溯点已重定向到集合内 qa-ddd-code-reviewer；ddd-domain-interactions（未入选，留在 ../others/）在引用处标注"外部可选"

新增 skill 入集规则：先定时序阶段 → 按前缀改名并同步 frontmatter `name:` → 检查跨 skill 引用 → 更新本 README。
