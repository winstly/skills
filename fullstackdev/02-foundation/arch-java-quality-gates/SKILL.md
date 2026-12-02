---
name: arch-java-quality-gates
description: Use when 用户要在 Java/Maven 工程落地质量门禁(quality gate)/规范化：工程骨架、质量检查、静态扫描、代码风格、安全/依赖漏洞扫描(CVE)、版本收敛、接入 enforcer/checkstyle/p3c/pmd/spotbugs/find-sec-bugs/findsecbugs/ArchUnit/jacoco/owasp/dependency-check/pitest、架构守护、老项目加规范/加卡点、升级门禁版本、覆盖率门禁、变异测试、AI 编码规范、p3c(阿里规约/Java 开发手册)、CI 卡点，或按设计文档落地 DDD 分层/六边形并配机器守护。涉及工程规范化、管起来类诉求也适用；不适用：Gradle、不提构建约束的纯重构、单次 code-review、纯 SonarQube 平台部署。
---

# Java 质量门禁体系落地

把一个 Java/Maven 工程（新建或存量）带入"门禁全绿、架构可机器守护、AI 可自迭代"的状态。

## 五条铁律（全流程约束，定义以此处为准）

1. **版本禁止凭记忆**。任何门禁版本号必须来自实时检索（核心件 Central+GitHub 双源、插件件 Central 单源+存在性核实，官网人工抽查为第三源）+ 字节码探针实测。本 skill 的模板和版本矩阵是**带日期的快照**，接入前必须用 `scripts/` 下的脚本复验。
2. **配置完成 ≠ 门禁生效**。每个门禁过**假门禁四问**：绑进生命周期了吗？失败阈值是不是形同虚设的默认值？故意违规一次它咬人吗？分析过程有没有 processing errors/静默跳过？再把 `references/gate-catalog.md` 的假门禁检测清单全表逐行过——四问是最低线，不是全部（PMD 在 JDK21 假绿的教训：阴性探针只验证"抓到的部分"，grep 日志里 processing errors 才能发现"没被分析的部分"）。
3. **实证优先于文档**。文档说"兼容"不算数——字节码 major version、jar 内 setter 名、effective-pom、插件 pom prerequisite 才是证据。官方建议也要过"我的工程结构"这道筛（如 DoNotIncludeJars 在集中式测试模块下会让 ArchUnit 全灭）。
4. **规范必须机器化**。用户提出的每条编码规范，当场翻译成 checkstyle/PMD/ArchUnit 可执行规则；翻译不了的说明原因并给代理方案（如"卫语句"→ 嵌套深度上限）。规范不进门禁等于没规范。
5. **闭环要证据**。交付以 `mvn clean verify` BUILD SUCCESS 输出为准；门禁报违规默认改代码不改规则，仅当规则与其引用的官方文档语义不符（交付说明附出处链接）才改规则。

## 三种模式

| 模式 | 触发 | 关键差异 |
|------|------|---------|
| 新建 | 空目录/新工程 | 全量落地：骨架 → 门禁 → 文档，一次到位 |
| 迁移 | 存量代码接入 | **基线起步、渐进收紧**（细则见阶段 4『迁移模式追加』）；不重构业务代码 |
| 迭代 | 已有门禁体系 | 增量改造，流程见『迭代模式』一节 |

**边界（可观测判据）**：适用=用户要求构建/CI 卡住质量（"管起来/加规范/上卡点/做门禁"类诉求）；不适用=用户只要改代码结构且不提任何构建/CI 约束（纯重构）、Gradle 等非 Maven 工程、单次 code-review、纯 SonarQube 平台部署。

## 工作流（五阶段）

### 阶段 1：判定开发环境

```bash
mvn -v            # Maven 版本（地板见片段 enforcer requireMavenVersion：jdk8 线 3.6.3+，17/21 线 3.9+）
java -version     # JDK 版本 → 决定用 assets/jdk{8,17,21} 哪套模板
ls <工作目录>      # 空目录=新建；有代码=迁移/迭代
```

- JDK 不够格（如门禁要求 21 而本机 17）：先解决运行时（下载 Temurin 到独立目录，构建时 `JAVA_HOME` 临时指定，不擅改用户系统环境变量），再继续
- 版本调研依赖 Maven Central 与 GitHub API（脚本 curl --fail 失败会自报）
- Windows 注记：脚本需 Git Bash（bash/curl/unzip/od，sed/grep 用 -E）；控制台默认 GBK，checkstyle/PMD/p3c/failsafe 等中文消息乱码——看规则名与 target/ 下 XML 报告，或加 `-Duser.language=en`；根目录放空 `.mvn/` 目录使 `maven.multiModuleProjectDirectory` 稳健解析（从子目录跑 mvn 否则指向子目录、配置找不到）

**完成判据**（步骤级收口；交付物级收口称"验收判据"）：JDK 线（8/17/21）与模式（新建/迁移/迭代）已明确，`mvn -v`/`java -version` 输出已记录。

### 阶段 2：构建工程骨架

**新建模式**：按 DDD 六边形多模块结构生成——模块依赖见 `assets/common/CLAUDE-template.md`『模块依赖铁律』表、命名尾缀与域内子分包见『命名与分包规约』（入站 web 契约模块命名 `adapter`，禁用 interfaces 等别名；ACL 防腐走依赖倒置：出站接口 `*Gateway` 定义在 domain/{biz}/gateway/，实现 `*GatewayImpl` 归 infrastructure/{biz}/gateway/，infrastructure 不依赖 application）、域内构造顺序见『新增业务域 SOP』（测试先行）、编码规约见『编码规范』节；设计文档对模块/目录有约定的以设计文档为准，否则按依赖表生成全部模块。

模块依赖方向以 CLAUDE-template『模块依赖铁律』表 + `assets/common/import-control.xml` 为唯一权威（对齐校验：改任一处后 diff 另一处，漂移以 CLAUDE-template 表为准修 import-control；ArchUnit 测试是第三实现面）。

基类先行（ResultDO/BaseDto/BaseParam/BaseResult/BaseValue/聚合根基类/异常/锁抽象——**抽象基类命名限 `Abstract*`/`Base*` 前缀**（p3c AbstractClassShouldStartWithAbstractNamingRule 白名单），聚合根基类命名如 BaseAggregateRoot，自然命名 AggregateRoot 首建即挂；设计文档要的 Field/FieldSet/FieldList 族需实现 Serializable，否则 PMD NonSerializableClass 咬人）→ 一个示例业务域按 TDD（先失败测试后实现，红→绿→重构，见 CLAUDE-template『TDD 工作法』）跑通写模式+读模式+ACL 防腐三条链路 → ArchUnit 架构守护测试与分层铁律同步落地。**结构规约同受铁律 4 约束（进可执行测试）。**

**迁移模式**：不重构业务代码。只做：识别现有模块结构 → 映射到分层（映射不进来的包保持原样，ArchUnit 规则先只覆盖能覆盖的）→ 基线扫描存量违规（`mvn verify` 全量跑一遍，各类违规数量记录进交付说明作为基线）。

**完成判据**：`mvn compile -q` 全绿；新建模式另需示例域三链路代码就位；迁移模式另需存量违规基线数写入交付说明。

### 阶段 3：检索门禁适配版本（禁止凭记忆）

1. `bash scripts/fetch_latest_versions.sh` 拿 12 门禁最新版（插件/核心拆行，行数以脚本输出为准；核心件=Central+GitHub 双源，插件件=Central 单源+存在性核实）
2. 对照 `references/version-matrix.md` 选 JDK 线候选版本
3. 关键构件跑 `bash scripts/probe_bytecode.sh` 实测字节码（换大版本时必做）
4. 查官方文档确认推荐配置参数（官网页面 curl 抓取，WebFetch 被拦就用 curl；每条结论带来源，查不到标"未能验证"）

**为什么禁止凭记忆**：版本兼容随发版漂移（checkstyle 13 的字节码门槛、owasp 的 NVD key 政策、surefire 3.6 的 skipTests 语义变更都是漂移实例）。记忆里的"最佳实践"过期即毒药。

**完成判据**：12 门禁每个都有版本证据链（版本+来源+字节码实测结论），未验证项已显式标注未能验证；载体（Spring Boot）与基础插件（compiler/shade）脚本不覆盖，需人工补查 Central。

### 阶段 4：集成全部门禁

1. 复制 `assets/jdk8`、`assets/jdk17`、`assets/jdk21` 三个目录下各一份 `pom-gates-snippet.xml` 中按阶段 1 判定 JDK 线选出的那一份，将其 `<snippet>` 并入父 pom（pitest 块、report-aggregate 按各自注释落位到测试集中模块）；复制 `assets/common/` 五个 XML 到 config/ 对应子目录：

   | 源文件 | 目标位置 |
   |--------|----------|
   | checkstyle.xml、import-control.xml | `config/checkstyle/` |
   | ruleset.xml | `config/pmd/` |
   | excludes.xml | `config/spotbugs/` |
   | suppressions.xml | `config/owasp/` |

   （CLAUDE-template.md 是阶段 5 的文档模板，不进 config/。）完成判据：pom 中每个 configLocation/配置引用路径都能解析到实际文件。
2. 按 `references/gate-catalog.md` 逐门禁核对：默认门禁（1-10）进 verify 生命周期，owasp 进 profile，pitest 手动触发
3. 全量 `mvn clean verify` 修到绿（**铁律 5**：修代码不改规则；改规则仅限与官方文档语义不符且附出处链接）。出现"阈值先调低/探针先删/加 -Dxxx.skip"念头 → 停下找根因（红旗自检/合理化对照见 assets/common/CLAUDE-template.md『门禁失败怎么读』节）
4. **假门禁检测**：按铁律 2 四问 + gate-catalog 假门禁检测清单全表逐行给结果
5. **阴性测试**：打**阴性探针**（故意违规的最小代码）——每个新门禁一次，确认 BUILD FAILURE 且报错含规则名与违规类/方法，然后清除探针。**不咬人的门禁不叫门禁。** 有特殊探针配方的门禁（p3c 的 @author 陷阱、spotbugs 的 MD5 与探针隔离、jacoco 的抬阈值、pitest 的变异数口径）见 gate-catalog 对应节；enforcer/checkstyle/owasp 直接故意违规一次即可。

**完成判据**：12 门禁的假门禁四问 + gate-catalog 全表逐行核对结果已留痕；每个门禁阴性探针咬人（报错含规则名与违规类/方法；owasp（需 NVD key 且首跑下载>20 分钟）/pitest（变异运行时长）本轮未跑的，交付说明写"未验证+原因+补验触发条件"即算过——其余门禁不允许标未验证）后已复绿；`mvn clean verify` BUILD SUCCESS 已贴输出。**迁移模式放宽期例外**：failOnViolation=false 的门禁以"报告检出探针违规"为咬人判据（或探针期临时开启 failOnViolation 验证后恢复），收紧后恢复 BUILD FAILURE 判据。

#### 迁移模式追加（阶段 4 附加细则）

存量违规基线起步、渐进收紧——ArchUnit 用 FreezingArchRule 冻结存量；checkstyle/pmd 违规量大时先 `failOnViolation=false` + 报告基线，按模块/按规则逐步收紧；jacoco 阈值从实测基线起步。

### 阶段 5：落地规范文档

交付两个文档（模板：`assets/common/CLAUDE-template.md`）：

1. **CLAUDE.md（AI 自迭代协议）**——门禁体系的灵魂：验证命令、依赖铁律表、命名与分包规约、子域盘点表（核心/通用/支撑 → 建模策略与门禁档位）、开发模式选型表、TDD 工作法、新增业务域 SOP（测试先行）、编码规范（机器强制的标注执行者）、门禁失败怎么读、防作弊红线（禁止为过门禁删规则/注释测试/skip）
2. **README.md（人类入口）**——快速开始、门禁清单表（版本+作用）、按需门禁用法

**完成判据**：CLAUDE.md/README 里每个命令逐一实跑并留输出（含 Windows 控制台 GBK 乱码这类环境注记）。

## 迭代模式（对已有门禁体系的工程）

触发场景：升级门禁版本 / 增补新门禁 / 用户提出新编码规范。
流程（跳过阶段 1/2 的环境与骨架建设，直接进入增量环节）：定位增量（= 把用户诉求映射成改动对象清单：哪个门禁/哪条规则/哪条规范，逐条列出才算定位完）→ 版本复验（阶段 3）→ 集成（阶段 4 摘取）→ 阴性测试 → **文档同步**（CLAUDE.md/README 不同步 = 交付不完整）。

**完成判据**：增量清单已逐条列出；阶段 3/4 判据**按增量范围**达成（只对增量涉及的门禁做版本证据链/四问/全表/阴性探针）；CLAUDE.md/README 与本次变更 diff 已同步。
用户口头提的每条新规范走铁律 4 当场机器化。

## 交付物与验收判据

| 交付物 | 验收判据 |
|--------|----------|
| 可构建的工程（或改造后的存量工程） | `mvn clean verify` BUILD SUCCESS（贴输出） |
| `config/` 全部门禁配置（按阶段 4 映射落位） | effective-pom 无重复 execution；每个默认门禁至少一次阴性测试通过 |
| ArchUnit 架构守护测试（DDD 场景） | 规则可执行且阴性探针咬人 |
| 集成测试（含 IT 时） | `test/target/jacoco-it.exec` 存在且聚合报告 IT 覆盖非 0（防 IT 覆盖静默丢失） |
| CLAUDE.md + README | 其中命令全部可复跑 |
| 交付说明 | 版本均有出处（双源交叉+字节码实测）、未验证项已标注；迁移模式含基线违规数与收紧计划 |

## 资源索引

- `scripts/fetch_latest_versions.sh` — 12 门禁最新版本双源交叉（接入/升级选版本前跑）
- `scripts/probe_bytecode.sh` — jar 字节码 JDK 要求探测 + setter 存在性检查（换大版本必跑）
- `references/gate-catalog.md` — 12 门禁官方推荐配置、假门禁清单全表、已知坑与高频咬人规则（集成/排障时读）
- `references/version-matrix.md` — JDK8/17/21 三线版本快照（2026-12 实测）+ checkstyle.xml 跨版本兼容结论 + 复验方法（选版本时读）
- `assets/common/` — 实战验证过的配置文件（checkstyle.xml/import-control.xml/ruleset.xml/excludes.xml/suppressions.xml）与文档模板 CLAUDE-template.md（阶段 4/5 复制用）
- `evals/evals.json` — 回归用例（三模式/新规范/升级/设计文档/触发/拒绝面，带 expectations，条数以文件为准）
- `assets/jdk8`、`assets/jdk17`、`assets/jdk21` 目录下各一份 `pom-gates-snippet.xml` — 三条 JDK 线各自的父 pom 门禁片段（按阶段 1 判定的 JDK 线选其一；含 surefire/failsafe 显式声明 + argLine 注入链 + IT 覆盖三件套中的两件；第三件 report-aggregate 落在测试集中模块，配置见 gate-catalog 10 节）
