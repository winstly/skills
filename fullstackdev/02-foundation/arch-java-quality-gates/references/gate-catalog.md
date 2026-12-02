# 12 门禁目录：官方推荐配置、假门禁陷阱、已知坑

> 每接一个门禁，按铁律 2 的四问与本清单要求全表逐行给检测结果；辨析行须逐条声明命中/未命中，以"表见底"为完成条件。
> 本表案例与结论均为 2026-12-01 前后实测，行内不再逐条注日期；跨期对比数字保留口径。

## 假门禁检测清单（铁律 2 的检测面；配置完成≠门禁生效，历史上全部真实踩过）

| 类型 | 假门禁形态 | 案例 | 检测法 |
|------|-----------|------|--------|
| 形态 | 插件放 pluginManagement 不绑 execution | pitest 放 profile 的 pluginManagement，生命周期里根本不存在 | effective-pom 看 execution |
| 形态 | 失败阈值默认永不触发 | owasp `failBuildOnCVSS` 默认 11（满分 10）| 查参数默认值 |
| 形态 | 只出报告不卡线 | jacoco 只配 report 不配 check | 临时抬阈值跑一次（配方见 jacoco 节） |
| 形态 | 与父 POM 托管 execution 重复 | 自定义 failsafe execution 与 spring-boot-starter-parent 托管的并存 → IT 跑两遍 | effective-pom 数 execution；数测试运行次数 |
| 形态 | check 空转（skip 分支） | jacoco check 在无 exec 数据/无 classes 时优雅跳过 | 看日志 "Skipping JaCoCo execution" |
| 辨析 | 依赖分析 fork 机制误解 | pmd/spotbugs 只绑 check goal 看似不执行分析——实际 plugin.xml 有 executeGoal fork，**不是**假门禁 | 别把真门禁误判成假的 |
| 形态 | **分析报错被降级成 WARNING 静默跳过** | PMD/p3c 在 JDK21 下假绿：pmd-core 6.55 自带 asm 9.4 只认 major 64，解析 JDK21 字节码逐文件 PMDException 被跳过、0 违规假绿（实测） | 构建日志 grep "processing errors"；跑阴性探针必须真被抓。注意区分下一行的良性噪音 |
| 辨析 | **良性噪音 ≠ 分析失败** | p3c 2.1.1 的 XPath 用 PMD 6.55 废弃属性，`Use of deprecated attribute ... by XPath rule` WARNING 堆栈随模块/类数量增长（9 模块构建实测 240 处，含完整异常栈）；不阻断检出 | 判据只看 pmd.xml `<error>` 元素=0 + 阴性探针命中；grep 特征串 `deprecated attribute` 可识别 |
| 形态 | **execution 级 configuration 被 fork 的子 goal 静默忽略** | pmd:check/spotbugs:check fork 分析目标时只读**插件级**配置：rulesets/effort/threshold 写在 execution 里 = pmd 跑默认规则集、spotbugs 用默认阈值，看起来绿实际啥都没查（评估实测） | 门禁参数一律放插件级 `<configuration>`；阴性探针验证命中的是**预期规则集**的规则 |
| 形态 | **pitest 静默假绿（版本分层）** | 1.9.x：纯测试模块**不产出变异且整体 BUILD SUCCESS**（空转不报错，1.9.11 实测——此前"FAILURE"表述仅在特定调用形态成立，已废）；1.30.x：crossModule=true 可在测试集中模块跑，但 **绿套件前置**要求模块测试在 pitest junit5 runner 下全绿（failsafe 绿≠pitest 绿：failsafe 形态 IT 会"did not pass without mutation"，需 excludedTestClasses/targetTests 收窄或只用纯 UT 套件） | 1.9.x 放有 main+test 的模块；1.30.x 先验绿套件再跑；验收一律看 mutations >0 |
| 形态 | **注入链缺一环 = 覆盖率假门禁** | jacoco IT 三件套的 prepare-agent-integration 忘写 `<propertyName>jacoco.it.argLine</propertyName>`（两 agent goal 默认同用 argLine）→ failsafe 不带探针、jacoco-it.exec 不生成、聚合 IT 覆盖静默为 0（双版本对照实测：含/不含 propertyName 各跑一次） | 验收：`test/target/jacoco-it.exec` 存在且聚合报告 IT 覆盖非 0 |

四问检测结果的填写样例（jacoco，逐行给结论）：

| 门禁 | Q1 绑生命周期 | Q2 阈值非默认 | Q3 阴性探针咬人 | Q4 无静默跳过 | 清单行结论 |
|------|--------------|--------------|----------------|--------------|-----------|
| jacoco | ✅ check@verify（effective-pom 见 1 个 execution） | ✅ 0.30（非默认 0） | ✅ 抬阈值 0.95 探针 BUILD FAILURE | ✅ 休眠分支已辨析（missing exec data ≠ 假绿） | 真门禁 |

## 各门禁要点

### 1. maven-enforcer
- 多模块推荐规则：`reactorModuleConvergence`、`dependencyConvergence`、`banDuplicatePomDependencyVersions`、`requirePluginVersions`（会抓默认生命周期绑定的 site 插件版本漂移——需 pin 全套生命周期插件：clean/resources/compiler/jar/install/deploy/site）
- `reactorModuleConvergence` 使 `mvn -pl <module>` 单模块调试必挂（父 POM 不在 reactor，实测 3 次踩中）——单模块操作用 `mvn -pl <module> -am` 或全 reactor
- `requireUpperBoundDeps` 在 Spring Boot BOM 树下先 `level=WARN` 观测（level 是 enforcer 通用子元素，对所有规则有效）
- `requireMavenVersion` 地板要对齐所用插件的前置（surefire 3.6.1 要 3.6.3，其 pom prerequisite 可查）
- `bannedDependencies` 默认禁 `com.alibaba:fastjson`（CVE 史）。**与设计文档冲突时的取舍**：若设计文档要求 fastjson 注解（如 `@JSONField(serialize=false)`），二选一并声明——推荐改 Jackson `@JsonIgnore` 保持禁令；确需 fastjson 则显式移除禁令并写理由（实测冲突案例）
- `requireReleaseDeps`（防 SNAPSHOT）属于发布流水线 profile，不进默认构建（模块互依赖 SNAPSHOT 会全灭）

### 2. p3c（阿里规约）
- 接入：`p3c-pmd` 挂 maven-pmd-plugin 的**插件 dependencies**（与 p3c 仓库自检方式一致）
- 全量 = 10 个 ruleset（comment/concurrent/constant/exception/flowcontrol/naming/oop/orm/other/set），共 **56 条**（2026-12 解剖 p3c-pmd-2.1.1.jar 实测：6+9+2+3+4+11+7+1+7+6）
- **p3c 没有圈复杂度和卫语句检查**（解剖 jar 实证）——用 checkstyle CyclomaticComplexity + NestedIfDepth 补位，单源配置避免双口径
- **类注释只写 @author，禁 @date 等非标准标签**：ClassMustHaveAuthorRule 官方示例带 @date 但校验只认 @author，而 checkstyle JavadocType 会把 @date 判"未知标签"直接构建失败（实测 17 处违规）
- **ClassMustHaveAuthor 是注释全文正则** `.*@[Aa]uthor.*`（jar 解剖实证，flags 34=DOTALL|CASE_INSENSITIVE）：注释任意位置出现该字样即通过——**阴性探针注释禁止包含 @author 字样**，否则探针假阴性误判 p3c 为假门禁
- **POJO 族规则按类名后缀生效**（jar 内 namelist.properties 实物仅 POJO_SUFFIX_SET=["DO","DTO","VO","BO"]，**大小写敏感**：`BaseDto` 不命中、`BorrowCreateReqDTO` 命中）：命中类的字段用包装类型、禁字段默认值、必须覆写 toString。**基类也命中**——`ResultDO` 撞 `*DO`，`boolean success` 字段直接违反 PojoMustUsePrimitiveField（实测首建即挂）
- **命名白名单口径**：类名后缀 PO/DTO/DAO 合规（ClassNaming 正则），但方法/变量名的 lowerCamel 白名单**不含 PO**——`toPO`/`bookPO` 违规，写 `toPo`/`bookPo`；`toBookDTO` 合规（豁免来自 POJO 后缀机制；LowerCamel 白名单实物仅 ["DAOImpl"]）
- **实现类后缀**：实现 `*Service`/`*DAO` 接口的类必须 `Impl` 结尾（ServiceOrDaoClassShouldEndWithImplRule，jar XPath 实测）——自定义服务实现类容易踩
- **豁免语义需解 jar 才可见**（误判成本高，两条最常踩）：EqualsAvoidNullRule 对 `!=null &&`/`==null ||` 组合上下文豁免；StringConcatRule 只查**循环体内**字符串拼接（消息原文 inside a loop body；循环外赋值拼接不触发——正反探针实测）
- **流程规约两条常咬人**：AvoidComplexConditionRule（if/三元条件里 `&&`/`||` 合计 >1 即违规；return/赋值表达式不受限——复杂判断提取布尔方法）；AvoidNegationOperatorRule（`!(关系/相等表达式)` 禁用，`!方法调用()` 不受限）
- 求值时的 `deprecated attribute` WARNING 是良性噪音（见假门禁清单），不影响检出
- 已停更（2020），官方明确不做 PMD7 移植 → 锁 PMD6 是架构级取舍，需写进 pom 注释

### 3. checkstyle
- 插件默认捆绑老版本 core，用插件 dependencies 覆盖版本（官方推荐模式）
- Javadoc 强制面实测口径：类/方法/字段/枚举常量 Javadoc 全部强制——JavadocVariable 默认 tokens=VARIABLE_DEF+ENUM_CONSTANT_DEF（9.3/12.3.1/14.5.0 javap+行为实测一致；全版本无 MissingJavadocVariable，字段存在性由 JavadocVariable 兜底）。⚠️ 实证教训：该 check 的 meta XML 写着 default-value="ENUM_CONSTANT_DEF"，但字节码 getDefaultTokens() 直调 getAcceptableTokens() 返回全集——**meta 标注不可信，以 javap/行为实测为准**（铁律 3 案例）。要放开字段 Javadoc 显式配 tokens=ENUM_CONSTANT_DEF 或 suppression。标签齐全性由 JavadocMethod 强制（allowMissingParamTags/allowMissingReturnTag 默认 false——**缺 @param/@return 构建失败**；@throws 检查由 validateThrows 锁定且默认 false，本模板不开）；泛型类必须 `@param <T>`；`allowedAnnotations=""` 关掉 @Override 豁免（覆写方法可写 `/** {@inheritDoc} */` 快捷过——无参/有参/非 void 覆写均实测通过）；**toString/hashCode/equals 无名字豁免**（ignoreMethodNamesRegex 无默认值）。⚠️ 9.3/12.3.1 的 MissingJavadocMethod 因 minLineCount 默认 -1 会对**单行方法体**静默豁免（与名字无关；14.5.0 已修）——本模板已显式 minLineCount=-2 封洞，回归用单行体探针 `public String toString() { return "x"; }`
- 分层依赖用 ImportControl（详见 version-matrix.md 的坑清单）
- **RegexpSinglelineJava 规约三件套**（行内 FQN + 裸判空 + 裸 equals，均随附 checkstyle.xml）：裸判空 `==\s*null\b|!=\s*null\b` 的 `\b` 防 `== nullValue` 误伤，ignoreComments 只豁免注释行——字符串字面量内容（`"a == null"`）误报走 suppression；裸 equals 用负向后顾白名单（Objects/StringUtils/ObjectUtils/Arrays），已知豁免面=变量名以白名单词结尾（`myObjects.equals` 被误放）。探针：`if (s == null) {}`、`a.equals(b)` → BUILD FAILURE 含提示语
- 大版本升级先跑 probe_bytecode.sh——"最低 JDK"随版本漂移

### 4. pmd
- `analysisCache=true` 增量提速；`printFailingErrors=true` CI 可见
- 只绑 check goal 即可（fork pmd goal 是官方机制），但 **rulesets 必须放插件级 configuration**——check fork 的 pmd 目标读不到 execution 级配置，会静默跑默认规则集（假门禁清单有案例）
- **JDK21 线必加 asm 9.11.1 直插件依赖**（见假门禁清单"WARNING 静默跳过"行）：pmd-core 6.55 自带 asm 9.4 读不了 major 65 字节码，触发字节码解析的文件逐个 PMDException 跳过；直插依赖覆盖传递依赖即可遮蔽，asm 向后兼容无副作用。验证法：跑阴性探针 + grep 无 "processing errors"（deprecated attribute 噪音不在此列）
- **ruleset 全量引入 bestpractices+errorprone，高频咬人且常比 p3c 严**（编码规范必须如实覆盖）：AvoidLiteralsInIfCondition（**仅 if 条件**中的字面量提常量——三元不查（6.55 XPath 实测只匹配 IfStatement）、null 判空不受限、方法实参/变量初始化不在检查范围；PMD 白名单 -1、0（p3c 放行 0/1/-1，PMD 连 `1` 也禁），不必过度抽取）；AvoidFieldNameMatchingMethodName（字段名不得与同类任一方法名相同，含静态工厂）；AvoidDuplicateLiterals（同一**字符串**字面量（长度≥3）同文件 ≥4 次须提常量，首建即挂）；PreserveStackTrace（catch 后重抛新异常必须带原因为 cause，否则丢栈）；AvoidCatchingGenericException（PMD5 旧名 REC_CATCH_EXCEPTION，在 category/java/design.xml，**默认 ruleset 未引入**——要机器化需单规则引入 `<rule ref="category/java/design.xml/AvoidCatchingGenericException"/>`，勿整类 design）：**连 RuntimeException 也禁**（规则描述原文列举 "NullPointerException, RuntimeException, Exception"，三线实测 catch(RuntimeException) 首建即挂）——"异常转 ResultDO"用具体异常多 catch（如 `catch (BizException | IllegalArgumentException ex)`）；阴性探针 catch(Exception)/catch(RuntimeException) 均咬人；AvoidBranchingStatementAsLastInLoop（循环体最后一条语句禁 break/continue/return，改写循环尾）；AbstractClassWithoutAbstractMethod（**无抽象方法的抽象类直接违规**——Base* 默认实现基类首建即挂；解法：改具体类 / implements Serializable 等接口豁免 / 加抽象方法，实测豁免条件=有 extends 或 implements）。AbstractClassShouldStartWithAbstractNamingRule 白名单 = ^(Abstract|Base).* 前缀（jar 实证）——模板 Base* 命名合规
- **NoTernaryExpression 是本模板自定义 XPath 规则**（非官方规则集成员）：`class="net.sourceforge.pmd.lang.rule.XPathRule"` + xpath `//ConditionalExpression`（三目 AST 节点，PMD 6/7 同名），property 用 `<value>` 子元素写法兼容 PMD 6/7——自定义规则无官方背书，接入时阴性探针必跑（`int x = flag ? 1 : 2;` → BUILD FAILURE）

### 5+6. spotbugs + find-sec-bugs
- 官网 check 示例基线：`effort=Max`、`threshold=Low`、`xmlOutput=true`、显式 `failOnError`/`maxAllowedViolations=0`；**参数放插件级 configuration**（execution 级会被 fork 的分析目标忽略）
- **find-sec-bugs 挂法（版本敏感）**：4.7.x 下挂插件 `<dependencies>` **探测器不加载**（MD5 阴性探针 0 命中=安全扫描假门禁，JDK8 线实测）——统一用 PluginArtifact `<plugins>` 配置形式（4.7.3.6 与 4.10.x 实测均加载）。接入后必须用安全阴性探针（MD5 摘要 → WEAK_MESSAGE_DIGEST_MD5）实测命中，0 命中就是没加载
- **spotbugs 本体探针（与 PMD 抢跑隔离）**：PMD 全量规则集会抢先命中多数经典 spotbugs 探针（构建在 pmd 阶段即挂）——实测被抢跑/不触发的：DLS_DEAD_LOCAL_STORE、URF_UNREAD_FIELD（撞 PMD UnusedLocalVariable/UnusedPrivateField）、equals-without-hashCode（撞 OverrideBothEqualsAndHashcode）、SE_BAD_FIELD（撞 NonSerializableClass；**接口类型字段例外**——PMD 不查接口字段，SE_BAD_FIELD 独立命中，实测函数式接口注入点被抓；修法：该接口 `extends Serializable` 或字段 transient）、new Double()（撞 PrimitiveWrapperInstantiation）、DM_DEFAULT_ENCODING（0 命中不触发）。**聚合根/实体工厂模式坑**：静态工厂+私有空构造+工厂置字段会被 UWF_FIELD_NOT_INITIALIZED_IN_CONSTRUCTOR 连挂（threshold=Low 即触发，双线实测）——字段进全量参数构造器初始化、工厂委托构造，或 excludes 带理由精确排除。
- **写方法校验×圈复杂度调和**：聚合根写方法"校验+改状态"天然超 CyclomaticComplexity max=10——按字段组拆 `validateXxx` 私有方法，单方法校验分支 ≤7（实测调和）。
- **PMD 不抢先且 SpotBugs 稳定命中的探针**：NP_BOOLEAN_RETURN_NULL（三线实测，跨平台主探针）/ DMI_HARDCODED_ABSOLUTE_FILENAME——**DMI 探针字面量平台敏感**：`/etc/passwd` 在 Windows 下 0 命中（两轮对照实测），Windows 须用盘符形态（如 `C:/Windows/win.ini`），0 命中时先换平台对应路径再怀疑门禁；CT_CONSTRUCTOR_THROW **仅 spotbugs 4.8.0+ 存在**（4.7.x 无此 pattern，JDK8 线勿用——第三探针用 NP_BOOLEAN_RETURN_NULL 双打）。CT_CONSTRUCTOR_THROW 探针类命名避开 excludes.xml 的 (Value|Aggregate|Entity)（该 Match 只圈此 pattern；EI_EXPOSE_REP 族为全局排除），否则 0 命中被误判假门禁
- 新 detector 的信息性提示（如 SPRING_ENDPOINT）用精确 Match 排除并注释理由，禁止裸 `<Bug>` 全局排除
- 不加 SECURITY includeFilter = 跑核心+安全全量超集，比"只跑安全"更严，方向正确
- **测试源默认不扫描**：checkstyle `includeTestSourceDirectory`、pmd/spotbugs `includeTests` 默认 false——测试代码不进 checkstyle/pmd/spotbugs（影响 p3c 的 TestClassShouldEndWithTestNamingRule：默认配置下该规则**休眠**；一旦开启测试扫描，`*IT` 命名会撞它。取舍二选一：改名 `*IntegrationTest` 并配 failsafe includes，或对该规则做带理由的精确排除）

### 7. ArchUnit
- 注解 import 速查：`@ArchTest`/`@AnalyzeClasses` 在 `com.tngtech.archunit.junit`（**非 `.junit5`**——archunit-junit5 是 artifactId 不是包名，笔误即编译失败）
- 分层规则 + 命名规则 + 禁内部类 + 切片无环：`SlicesRuleDefinition.slices().matching("..某层包..").should().beFreeOfCycles()`（`GivenSlices` 无 `beFreeOfCycles()` 直连方法，1.5.1 javap 实测——速记写法照抄编译不过）
- **import 路径**：`slices()` 在 `com.tngtech.archunit.library.dependencies.SlicesRuleDefinition`（不在 ArchRuleDefinition）；元素类 `JavaClass` 与集合类 `JavaClasses` 勿混。**API 形态坑**（1.5.1 javap 实测）：包选择四方法真名 = `resideInAPackage`（注意单 a！无 resideInPackage）/ `resideInAnyPackage`（多参）/ `resideOutsideOfPackage`（单参）/ `resideOutsideOfPackages`（复数，非 AnyPackage）；`ClassesShould` 无 `haveSimpleNameMatching`/`haveSimpleNameEndingWithAny`——命名谓词用 `haveSimpleNameContaining` / 单参 `haveSimpleNameEndingWith` / `haveNameMatching`（正则）；依赖遍历用 `getDirectDependenciesFromSelf()`（返回 Set<Dependency>，目标名取 `dependency.getTargetClass().getName()`——**数组类型名形如 `[Lx.y.Z;` 会逃逸包前缀白名单**，enum 的 values() 必引入自类型数组依赖，先归一为元素类型再做前缀匹配）。**包模式用精确模块根**（`com.example.ddd.model..`）：`..model..` 会同时命中 `domain.borrow.model` 等同名子包（实测 73 处误报），用通配前先 grep 同名包段
- **禁内部类的正确写法**（`JavaClass::isMemberClass`）：

  ```java
  classes().that().resideOutsideOfPackage("..test..")   // 单参数；或你的排除范围
      .should(new ArchCondition<JavaClass>("不是内部类") {
          @Override public void check(JavaClass c, ConditionEvents events) {
              boolean violated = c.isMemberClass() || c.isNestedClass();
              if (violated) events.add(SimpleConditionEvent.violated(c, c.getName() + " 是内部类，业务代码禁止内部类"));
          }
      }).check(importedClasses);
  ```

  ⚠️ **禁止用 `noClasses().should(自定义条件)` 实现否定规则**：`noClasses()` 把条件包进 NeverCondition，其事件反转语义会把 violated 翻转为通过——**规则永不触发**（假门禁，字节码实测 + 阴性探针暴露）。否定断言一律用 `classes().should(...)` 在 check 里判定 violated。
- **测试集中在独立模块时禁止 DoNotIncludeJars**——业务类以本地仓库 JAR 进 classpath，排除后规则匹配 0 个类直接失败（1.5.x failOnEmptyShould 默认 true）。**与 jupiter 6.x 同用必须 import junit-bom 统一 junit-platform 版本**（archunit-junit5 传递 platform 1.14.4 撞 6.1.3 → enforcer dependencyConvergence 失败；bom 统一后 ArchUnit 引擎正常，实测）
- 迁移老项目存量违规多时用 FreezingArchRule 冻结存量、增量一票否决

### 8+9. surefire / failsafe
- 版本一律**显式声明插件 + pin**：Boot 经 spring-boot-dependencies 的 pluginManagement 托管 surefire/failsafe **版本**（3.5.16 effective-pom 实测 surefire=3.5.6，2.7.18 与 3.5.16 同形）；Boot 只给 failsafe 加 integration-test+verify **execution**、不给 surefire 加配置；非 Boot 工程两个版本属性是死配置——两插件均显式声明+pin 最稳
- **argLine 注入链**：jacoco prepare-agent 通过 `argLine` 属性注入探针，surefire/failsafe 需 `<argLine>@{argLine}</argLine>`（IT 用 `@{jacoco.it.argLine}`，见 jacoco 节三件套）+ 空属性兜底——缺失则照抄模板即**假覆盖率门禁**（agent 不进测试 JVM，exec 不生成，check 优雅跳过）
- **failsafe 绑定的两种形态**：Boot 父 POM 已托管 integration-test+verify execution 时只声明插件、**勿再写 execution**（否则 IT 跑两遍）；非 Boot 工程必须显式声明单 execution 双 goal，否则 IT **根本不跑**（反方向假门禁）
- **3.6.x 起 `-DskipTests` 不再跳过 IT**，用 `-DskipITs`（官方口径：maven.apache.org/surefire/ 主页 3.6.0-M2 条目"-DskipTests no longer skips Failsafe" + JIRA SUREFIRE-823）
- 空 `<argLine></argLine>` 属性兜底防 jacoco `@{argLine}` 报错（官方推荐）

### 10. jacoco
- check 绑 verify，BUNDLE LINE COVEREDRATIO 起步阈值见 pom 片段模板值（随版本复验调整），随用例补齐抬升
- **IT 覆盖三件套**（定义以此处为权威，pom/模板注释为自足镜像；缺一环 IT 覆盖静默丢失）：
  1. `prepare-agent-integration` execution **必须显式 `<propertyName>jacoco.it.argLine</propertyName>`**——两个 agent goal 默认属性同为 argLine（仅 phase/destFile 不同，插件描述符实测），不写则 `@{jacoco.it.argLine}` 永远落空
  2. failsafe `<argLine>@{jacoco.it.argLine}</argLine>`（+ 空属性兜底）
  3. 测试模块 `report-aggregate` execution
  验收判据：构建后 `test/target/jacoco-it.exec` 存在且聚合报告 IT 覆盖非 0（双版本对照实测：缺 propertyName 时聚合里 IT 覆盖类全 0）
- 多模块聚合：测试集中模块配 `report-aggregate`，且**必须显式直接依赖全部业务模块**（只聚合直接依赖，传递依赖不进报告——实测只出 1/8 模块的坑）。最小配置示例：

  ```xml
  <execution>
      <id>jacoco-report-aggregate</id>
      <phase>verify</phase>
      <goals><goal>report-aggregate</goal></goals>
  </execution>
  ```
- 官方无 aggregate-check；per-module check 在"测试集中"结构下是休眠布防——验收口径要诚实写明
- 阴性测试标准配方：**临时把阈值抬到实测覆盖率之上**（如 0.30→0.95）跑一次确认咬人，再复原并记录实测值；不要造低覆盖模块（与 Javadoc 全覆盖叠加 = 大量带注释的死代码）。两个前置（缺一探针无处咬人，均实测踩中）：① 抬阈值的目标模块须有**模块内测试**产出 exec 数据——纯"测试集中"结构下业务模块全无 exec，check 优雅跳过、抬到 1.00 也 SUCCESS，先补一个模块内单测作数据面；② 实测**已满覆盖**（LINE=1.00）时无"之上"可抬——改 BRANCH/COMPLEXITY 计数器抬阈值，或临时加一个无覆盖探针类制造缺口，咬人后一并复原

### 11. owasp dependency-check
- 密钥用 `nvdApiKeyEnvironmentVariable`（密钥不进命令行/进程列表，通用密钥卫生）
- **GHSA-qqhq-8r2c-c3f5 的实情**：nvdApiKey 配置值会被 debug 日志（`mvn -X`）明文打印——PoC 用的正是环境变量形式；用修复版 dependency-check，且**勿带 `-X` 交构建日志**（该 advisory 与"命令行传参泄露"无关，勿引用错）
- `aggregate` goal 只在根工程跑一次 + `inherited=false`；每模块跑 check = NVD 分析重复 N 次
- 首次下载 NVD 20 分钟+，7 天内增量秒级，CI 必须缓存 NVD 库目录
- suppression 文件每条带理由和复查期限（防 suppression 腐化），命名空间用 1.4（parser 白名单 1.1–1.4，13.0.0 实测；公网 XSD 地址仅挂到 1.3，见 404 不代表配置错）

### 12. pitest
- junit5 插件挂 **pitest-maven 的插件 dependencies**（官方 README 原文：不能放项目 classpath），注意版本兼容矩阵
- 手动命令**必须带版本**（`org.pitest:pitest-maven:{pitest.version}:mutationCoverage`）：不带版本解析到最新线，JDK8 会撞 JDK11+ 字节码直接 UnsupportedClassVersionError（JDK8 线=1.9.x，17/21 线=1.30.x）。**命令生效前提**：pom 已配 pitest-maven（含 junit5 插件挂其插件 dependencies + targetClasses）——裸 pom 直接跑命令对 JUnit5 工程无效，先落配置再跑
- 测试集中模块配 `crossModule=true`；**必须从根目录全反应堆触发**——`-pl` 单模块跑时依赖是 JAR，pitest 变异不到（实测 No mutations found）；父 pom pluginManagement 设 skip=true 默认全模块跳过，测试模块显式 skip=false
- **targetClasses 用真实包根**（模板为 `com.example.ddd.domain.*`，换包根同步点——清单见 CLAUDE-template『换包根时五处同步』）——包根不匹配 = `No mutations found` 静默假绿。**纯测试模块配法按版本分层**：1.9.x 无效（NonEmptyProjectCheck 要求 main+test 并存；crossModule 参数不存在）→ JDK8 线放有 main+test 的模块（如 domain）跑；1.30.x + crossModule=true 可放测试集中模块（实测可用）。**crossModule 的测试面 = 配置所在模块自身的测试类**（业务模块单测不参与击杀）——抬击杀率补该模块 IT。failsafe 形态 IT 一般可直接参与击杀（纯内存 IT 实测绿套件通过、产出变异）；仅当 IT 含外部资源/超时才用 excludedTestClasses 收窄。全反应堆命令与"放某模块"指引的组合：命令始终从根目录跑（`-pl` 变异不到）；1.9.x 纯测试模块空转不产出变异且不报错（1.9.11 全反应堆实测：整体 SUCCESS、仅业务模块产出）；1.30.x 绿套件前置要求测试在 pitest runner 下全绿（failsafe 形态 IT 需 excludedTestClasses 收窄）
- `withHistory` 是开源便利参数，但 history 功能由商业插件 arcmutate_history 提供——开源版开启直接 PitError（实测）
- mutationThreshold 官方无推荐值：先跑基线报告实测（模板基线值见 pom 片段 pitest 块的 <mutationThreshold>），逐季抬升

## CI 接入要点（"CI 卡点"触发词的承载）

- 卡点本体 = `mvn clean verify`（全部默认门禁已绑 verify 生命周期），CI 步骤调它即卡质量
- `printFailingErrors=true` 已配（pmd/p3c 违规直接出现在 CI 日志）
- owasp 在 CI 跑：缓存 NVD 库目录（首次 20 分钟+，7 天内增量秒级）；密钥走 `NVD_API_KEY` 环境变量，勿带 `-X` 交日志
- Windows runner 注记：控制台 GBK 乱码看规则名/XML 报告，或 `-Duser.language=en`
