# 版本兼容矩阵（2026-12-01 快照）

> ⚠️ 本表是**带日期的快照**，不是永恒真理。官方发版后本表会过时——
> 接入前必须重跑 `scripts/fetch_latest_versions.sh`（拿最新版）+
> `scripts/probe_bytecode.sh`（验字节码），以实测为准，本表只做起点和交叉对照。
>
> 标注说明：✅=字节码/构建实测　📖=官方文档依据　🔍=待复验　⚠️=易踩坑（警示）

## 门禁 × JDK 线

| 门禁 | JDK 8 线 | JDK 17 线 | JDK 21 线 | 依据 |
|------|---------|----------|----------|------|
| enforcer | 3.7.0 | 3.7.0 | 3.7.0 | ✅ 三线构建实测 |
| checkstyle(core) | **9.3**（10.x 起需 JDK11 运行时） | **12.3.1**（13+ 需 JDK21） | **14.5.0** | ✅ 9.3=major52、12.3.1=major61、13.0.0/14.x=major65 实测 |
| maven-checkstyle-plugin | 3.6.0 | 3.6.0 | 3.6.0 | ✅ |
| p3c-pmd | 2.1.1（最终版，已停更） | 2.1.1 | 2.1.1 | ✅ major52；锁 PMD6，与 PMD7 互斥（alibaba/p3c#922 not_planned） |
| maven-pmd-plugin | 3.21.2 | 3.21.2 | 3.21.2 | ✅ PMD6 线最后补丁；3.22.0 起内置 PMD7 |
| spotbugs(core) | 4.7.3（**4.9+ 需 JDK11**；4.8.x 实测仍 major52） | 4.10.5 | 4.10.5 | ✅ 4.7.3/4.8.0/4.8.6=major52、4.9.0/4.10.5=major55 实测 |
| spotbugs-maven-plugin | 4.7.3.6 | 4.10.5.0 | 4.10.5.0 | ✅ 版本存在性核实 |
| findsecbugs-plugin | 1.12.0 | 1.14.0 | 1.14.0 | ✅（字节码）1.12.0/1.14.0 均 major52；🔍（兼容）与 spotbugs 4.7.3 的 detector API 兼容性待复验——JDK8 线保守 pin Java8 发布期版本；✅（行为）1.12.0×spotbugs 4.7.3.6 实测探测器加载+MD5 阴性命中（1.14.0×4.7.x 组合 🔍 待复验） |
| ArchUnit | 1.5.1 | 1.5.1 | 1.5.1 | ✅ major52 + JDK8/17/21 三线构建实测（2026-12-01） |
| surefire/failsafe | 3.6.1 | 3.6.1 | 3.6.1 | ✅（要求 Maven 3.6.3+，Java 8+；三线实测） |
| jacoco | 0.8.16 | 0.8.16 | 0.8.16 | ✅ 插件 major52 全 JDK 线通用 |
| owasp dependency-check | **9.2.0**（11+/13 需 JDK11） | 13.0.0 | 13.0.0 | ✅ 9.2.0=major52、11.1.0/13.0.0=major55（2026-12-01 实测） |
| pitest | 1.9.x + junit5 插件 1.0/1.1.x 线 | 1.30.2 + junit5 1.2.3 | 1.30.2 + junit5 1.2.3 | ✅ 1.9.11=major52（JDK8 线实测）；1.30.2=major55（killed 率与测试集强相关，勿当版本固有属性——历次快照 53.7%~93%）；junit5 插件 1.2.3 要求 pitest≥1.19.4（README 兼容矩阵） |
| Spring Boot（载体） | 2.7.x | 3.x | 3.x | 📖 Central 另并存 4.x 线（4.0.0~4.2.0），本模板锁 3.x：生态插件（p3c/spotbugs 系）对 4.x 未验证。注意 Boot 经 BOM 托管 surefire/failsafe 版本（3.5.16 effective-pom 实测托管）、只给 failsafe 加 execution，一律显式声明+pin |

## 基础插件与测试依赖建议线（载体外的高频选择，脚本不覆盖需人工补查）

| 依赖 | 建议 | 判读 |
|------|------|------|
| maven-shade-plugin | 3.6.x（Central 稳定线） | 非 Boot exec 包用；查 Central + probe 核字节码 |
| maven-compiler-plugin | 3.16.x（JDK8 线 3.11.0/3.16.0 实测可用、3.13.x 有坏区） | release 语义强相关 |

| 依赖 | 建议 | 判读 |
|------|------|------|
| junit-jupiter | JDK17/21 线取 Central 上一条稳定线（当前 6.1.x）；**与 archunit-junit5 同用必须 import junit-bom 统一 platform 版本**（传递 platform 1.14.4 撞 6.1.3 致 dependencyConvergence 挂，bom 统一实测通过）；**JDK8 线 pitest 组合用 5.10.x**（5.14.x 实测 Minion 崩、5.10.5 可用；6.x 需 JDK17） | Central `<release>` **本身可能含预发布**（实测 6.2.0-M1/3.0-rc5/4.0.0-beta-5 均挂 release）——人工剔除 -alpha/-beta/-M/-RC 后取稳定线；JDK8 线 pitest 1.9.x×junit5 插件 1.1.x×新 jupiter 有运行级不兼容实录（Minion 崩溃），变异测试标注可能不可用 |
| jackson-annotations | 2.x 末代稳定线（如 2.23） | 同上（实测 3.0-rc5 为 RC）；仅用 @JsonIgnore 等注解时无需大版本 |

## checkstyle.xml 属性名跨版本兼容性（实测）

本 skill 的 `assets/common/checkstyle.xml` 在 **9.3 / 10.26.1 / 12.3.1 / 14.5.0 通吃**（javap 实测 setter + 三线构建实测）：

| 检查项 | 9.3 | 10.26.1 | 12.3.1 | 14.5.0 |
|--------|-----|---------|--------|--------|
| JavadocMethod `accessModifiers`/`allowedAnnotations` | ✅ | ✅ | ✅（javap） | ✅ |
| MissingJavadocMethod/Type 存在 | ✅ | ✅ | ✅ | ✅ |
| ImportControl `file`(URI) | ✅ | ✅ | ✅（javap） | ✅ |

⚠️ 易踩的坑（都实测过）：
- JavadocMethod **没有** `scope` 属性（scope 属于 JavadocType/MissingJavadoc* 系；JavadocMethod 8.25 起改用 accessModifiers）——混用报"属性不存在"
- ImportControl 的 `url` 属性是 checkstyle 5.x/6.x 时代遗物，8.x 起移除——全部支持线（9.3+）**只用 `file`(URI)**
- 自定义提示用 `<message key="..." value="..."/>` **子元素**，不是 `message` 属性；key 从 jar 内 `com/puppycrawl/tools/checkstyle/meta/checks/**/XxxCheck.xml` 挖
- `NestedIfDepth` 的 `max` 是**嵌套深度**（首层 if 深度 0）：要"超过 2 层失败"应设 `max=1`
- ImportControl 根节点 `strategyOnMismatch` 默认 **disallowed**（默认全拒！）；子包默认 delegateToParent；**规则按文档顺序首匹配**——后置 allow 不能覆盖前面已命中的 disallow，例外把 allow 写在 disallow 之前，或用 `regex="true"` 负向前瞻（给直下子包开例外时两写法等效；regex 写法可匹配任意深度子包，严口径用 allow 前置写法）

## 复验方法

```bash
# 1. 拿最新版本（核心件=Central+GitHub 双源；插件件=Central 单源+存在性核实；官网人工抽查为第三源）
bash scripts/fetch_latest_versions.sh

# 2. 验字节码 JDK 要求（major 52=J8, 55=J11, 61=J17, 65=J21）
bash scripts/probe_bytecode.sh com/puppycrawl/tools/checkstyle/X.Y.Z/checkstyle-X.Y.Z.jar \
     com/puppycrawl/tools/checkstyle/api/CheckstyleException.class

# 3. 验属性名（换 checkstyle 大版本时）
JAVAP_GREP=setAccessModifiers bash scripts/probe_bytecode.sh <jar路径> <check类路径>
```

### probe_bytecode 代表性 class 速查

探针只认 jar 内真实存在的 class 路径，猜错会报"jar 中未找到"（已知反例：裸路径 `SpotBugsMojo.class` 不在 jar 根（真路径 `org/codehaus/mojo/spotbugs/SpotBugsMojo.class`）；`PotentialPathTraversalDetector.class` 全 jar 无此类（真名 `com/h3xstream/findsecbugs/file/PathTraversalDetector.class`））。
已实测可用的入口类：

| 构件 | 代表性 class |
|------|-------------|
| checkstyle | `com/puppycrawl/tools/checkstyle/api/CheckstyleException.class` |
| checkstyle（验 setter 用） | `com/puppycrawl/tools/checkstyle/checks/javadoc/JavadocMethodCheck.class` |
| spotbugs(core) | `edu/umd/cs/findbugs/BugInstance.class`（unzip -l 实测） |
| archunit（核心件） | `com/tngtech/archunit/archunit/1.5.1/archunit-1.5.1.jar` 内 `com/tngtech/archunit/core/domain/JavaClass.class`（**archunit-junit5 是聚合件不含核心类**，探针须用核心件） |
| pitest-junit5-plugin | `org/pitest/junit5/JUnit5TestPluginFactory.class`（unzip -l 实测）。版本兼容 pom 口径：1.2.2+ 构建目标 pitest 1.15.2、1.0.x/1.1.x 构建目标 1.9.0（pom 实证；README 称 1.2.3 需 ≥1.19.4 两源不一致取保守） |
| p3c-pmd | `com/alibaba/p3c/pmd/lang/java/rule/comment/ClassMustHaveAuthorRule.class`（unzip -l 实测，无 impl/ 目录） |
| findsecbugs-plugin | `com/h3xstream/findsecbugs/crypto/CustomMessageDigestDetector.class`（unzip -l 实测） |
| pitest-maven | `org/pitest/maven/PitMojo.class`（注意大小写：无 PITMojo） |
| dependency-check-maven | `org/owasp/dependencycheck/maven/BaseDependencyCheckMojo.class` |
| maven-compiler-plugin | `org/apache/maven/plugin/compiler/CompilerMojo.class` |
| maven-shade-plugin | `org/apache/maven/plugins/shade/mojo/ShadeMojo.class` |
| jacoco 核心件 | `org/jacoco/core/analysis/Analyzer.class`（major 49，unzip -l 实测） |
| jacoco 插件件 | `org/jacoco/maven/AbstractAgentMojo.class`（major 52——矩阵"插件 major52"断言的验证对象） |

**防复发 fixture（改 skill 文案后必跑）**：① checkstyle 最小配置跑 JavadocVariable（裸字段+枚举常量各一且**分行**——同行会被 getJavadocBefore 按行命中假阴性，断言都报错）② ImportControl 顺序正反各一例（allow 前置放行/后置拦截）+ 默认 disallowed 一例（未列举包 import 报错）③ `mvn help:effective-pom` grep surefire 版本行非空 ④ `grep -rn "换包根时四处" . | grep -v "防复发 fixture"` 断言 0 命中（排除本 fixture 定义行自身） ⑤ NestedIfDepth max=1 三层报错/两层通过正反例 ⑥ 单行方法体缺 Javadoc 正反例（9.3/12.3.1/14.5.0 都必须报错——防 minLineCount 豁免洞回归）。

maven-*-plugin 插件 jar 的 mojo 类布局不同（如 SurefirePlugin.class 不在直觉位置），速查不适用时按发现配方。其余构件按需发现：`curl -sf -o /tmp/x.jar <构件 url> && unzip -l /tmp/x.jar | grep '\.class$' | head -20`
挑一个不带内部类后缀的顶层 API 类（*Mojo/*Exception/*Factory 优先）再跑探针。
