# fullstackdev — Java 全栈（DDD 架构）skill 集

25 个 skill，统一 `fsd-` 家族前缀（对标 openspec 范式），按**研发时序**分 8 个阶段目录。分类轴心是"什么时候用它"（时序），不是"它产出什么"（产物）。

## 设计范式（三层）

- **L0 安装层**：仓库按阶段分目录存真身（人读友好）；`install.sh` 把每个 skill 平铺软链到 `~/.agents/skills/`（跨 harness 标准位），`~/.claude/skills/` 再软链指过去——改仓库即生效
- **L1 路由层**：`fsd`（无后缀的根 skill，对标 `openspec`）是家族入口——意图分发表（用户想要 → 用哪个 skill）+ 三条护栏（歧义报名字问 / 缺 skill 停下来报 / 多步串行移交）+ 六阶段调度
- **L2 执行层**：单点 skill 各自独立触发；**合并型 skill** 内部再做一次路由（SKILL.md 是表，知识在 references/ 或子目录 GUIDE.md）——渐进披露

合并判据：**独立触发意图 → 独立 skill（动词）；同一意图下的顺序步骤/知识章节 → 合并为 references（名词）**。

## 命名规则

`fsd-阶段前缀-名`（根 skill 为 `fsd`，无后缀）。家族别名触发词：**fsd**（对标 openspec 的 opsx）。统一前缀的收益：装进扁平 skills 目录后整族聚类排序、不与外部 skill 撞名（如 superpowers 的 tdd / diagnosing-bugs）。

## 阶段地图

| 目录 | 阶段 | skills |
|------|------|--------|
| 00-pipeline | 全流程编排 | **fsd**（根路由：意图分发表 + 六阶段调度，家族入口） |
| 01-modeling | 需求与领域建模 | fsd-model-ddd（六步合并：scope→subdomains→discover→aggregates→contexts→context-map，正文在 references/，中英双版） |
| 02-foundation | 架构与工程奠基 | fsd-arch-hexagonal / fsd-arch-java-gates / fsd-arch-frontend-gates |
| 03-backend | 后端编码实现 | fsd-dev-conventions（规约+阿里手册合并）/ fsd-dev-persistence（MySQL+MyBatis+MP 合并）/ fsd-dev-commons / fsd-dev-hutool / fsd-dev-jackson / fsd-dev-lombok / fsd-dev-mapstruct / fsd-dev-okhttp / fsd-dev-redis / fsd-dev-sa-token |
| 04-testing | 测试 | fsd-test-tdd（含 junit-mockito 子库）/ fsd-test-ddd-strategist |
| 05-review | 审查与调试 | fsd-qa-ddd-reviewer / fsd-qa-self-review / fsd-qa-diagnosing-bugs |
| 06-delivery | 交付部署与文档 | fsd-delivery-docker（basics+compose 合并）/ fsd-delivery-api-doc |
| 07-frontend | 前端开发 | fsd-frontend-vue（vue3+router+pinia 合并） |
| 08-toolkit | 通用提效 | fsd-tool-codegraph / fsd-tool-maven-search |

## 主链路

```
P0 需求接入(fsd-model-ddd#1) → P1 建模(fsd-model-ddd#2~6) → P2 奠基(arch-hexagonal + arch-*-gates)
→ P3 研发(test-tdd 先行 + dev-* 按需) → P4 审查(qa-self-review → qa-ddd-reviewer)
→ P5 交付(delivery-api-doc + delivery-docker)
```

完整调度表/交接物/门禁见 [00-pipeline/fsd/SKILL.md](00-pipeline/fsd/SKILL.md)。

## 口径权威

命名/分包/编码规约/依赖方向的一切口径以 `02-foundation/fsd-arch-java-gates` 的机器规则（checkstyle/PMD/ArchUnit/import-control）为准；其余 skill 是知识与方法论层。已知需对齐点：fsd-dev-conventions 的判空口径（Objects/Optional）以 gates 的 commons-lang3 优先规约为准。

## 安装

```bash
./install.sh            # 软链全部 25 个 skill 到 ~/.agents/skills/ 与 ~/.claude/skills/
./install.sh --copy     # Windows 无开发者模式时退化为复制
./install.sh --uninstall
```

## 未决事项

- codeguard 家族（在 ../others/）：跨语言 lint + 提交钩子 + fix，与 gates 仅在"Java lint"窄面重叠——是否入选取决于前端比重与 Codeguard 运行时
- ddd4j 整族（在 ../others/）：框架绑定技能族，若确认使用 DDD4J 框架则整套反转入选
- 原引用 ddd-model-review 的回溯点已重定向到集合内 fsd-qa-ddd-reviewer；ddd-domain-interactions（未入选，留在 ../others/）在引用处标注"外部可选"

新增 skill 入集规则：先定时序阶段 → 命名 `fsd-<阶段前缀>-<名>` 并同步 frontmatter `name:` → 判定独立动词还是既有 skill 的 references 章节 → 检查跨 skill 引用 → 在 fsd 根路由分发表登记 → 更新本 README。
