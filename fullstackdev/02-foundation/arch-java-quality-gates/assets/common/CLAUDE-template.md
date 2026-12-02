# CLAUDE.md — AI 自迭代操作手册（模板）

> 用法：复制到目标工程根目录，替换 `{占位符}`。本文件是 AI Agent 在工程内迭代代码的协议，
> 也是给人类的工程规约速查。设计文档见 `{架构设计文档名}`。

## 0. 验证命令（每次修改后必须执行）

```bash
# 全量验证（架构规则 + 测试 + 全部质量门禁），必须从根目录执行
mvn clean verify

# 快速编译检查（迭代中间态）
mvn compile -q

# 运行应用（先构建出 exec 包再启动）
mvn clean install
java -jar {bootstrap模块名}/target/*-exec.jar
```

> 单模块调试统一用 `mvn -pl <module> -am`；启动应用用 exec jar（`java -jar …`）。
> 勿用 `mvn -pl {bootstrap} spring-boot:run`：spring-boot:run 会 fork 生命周期触发 enforcer 的
> reactorModuleConvergence（单模块 reactor 必挂），`-am` 又把 run 施加到父 POM（无 main class）。
> spring-boot:run 仅限本地调试且必须带 `-Denforcer.skip`。
> 上述 exec jar 写法适用于 Spring Boot 载体。非 Boot 工程用 maven-shade 产 exec 包（实测可用）：

```xml
<plugin>
    <groupId>org.apache.maven.plugins</groupId>
    <artifactId>maven-shade-plugin</artifactId>
    <version>{按交付说明的版本证据/随附复验脚本取值}</version><!-- requirePluginVersions 要求 pin；脚本不覆盖基础插件，需人工查 Central -->
    <executions>
        <execution>
            <phase>package</phase>
            <goals><goal>shade</goal></goals>
        </execution>
    </executions>
    <configuration>
        <shadedClassifierName>exec</shadedClassifierName>
        <shadedArtifactAttached>true</shadedArtifactAttached>
        <transformers>
            <transformer implementation="org.apache.maven.plugins.shade.resource.ManifestResourceTransformer">
                <mainClass>{启动类}</mainClass>
            </transformer>
        </transformers>
    </configuration>
</plugin>
```

> 之后同样 `java -jar {模块}/target/*-exec.jar`。**Boot 多模块工程注意**：bootstrap 模块 repackage 时以同 id 覆盖托管 execution 并加 `<classifier>exec</classifier>`——否则 repackaged jar 顶掉主 artifact，test 模块无法依赖该模块。

**闭环红线**：声称"完成"前必须贴出 `mvn clean verify` 的 BUILD SUCCESS 输出。没跑验证的交付叫自嗨。

## 1. 模块依赖铁律（ArchUnit + checkstyle ImportControl 双重机器强制）

| 模块 | 允许依赖 | 明令禁止 |
|------|----------|----------|
| common | 无 | 所有业务层 |
| model | 无 | 所有其他模块（**含 common**） |
| facade | 仅 common（框架基类） | model/domain/application/infrastructure/adapter/bootstrap |
| domain | model/common + Spring 注解 | facade/application/infrastructure/adapter/bootstrap、MyBatis/Web/Redis/HTTP 客户端 |
| application | domain/facade/model/common | infrastructure/adapter/bootstrap、持久化框架（现机器化仅禁 org.apache.ibatis，其余按需补 disallow） |
| infrastructure | domain/model/common | application/facade/adapter/bootstrap |
| adapter | application/facade/model/common | domain/infrastructure/bootstrap |
| bootstrap | 聚合全部 | 无（只做装配不写业务逻辑——"禁业务逻辑"由 ArchUnit 承担，import-control 对 bootstrap 不禁 import） |
| test | 聚合全部被测模块（集成测试/ArchUnit 所在） | 不被任何模块依赖 |

**ArchUnit 测试依赖**：`com.tngtech.archunit:archunit-junit5:${archunit.version}`（test scope）。
依赖规则实现：`{test模块}/src/test/java/{包名}/arch/ArchitectureTest.java` + `config/checkstyle/import-control.xml`。
**与设计文档冲突时的取舍**：依赖/命名类冲突以本表 + import-control 机器规则为准（如设计文档把 ACL 防腐接口放在 application，实际口径是依赖倒置：出站接口 `*Gateway` 归 domain/{biz}/gateway/、实现 `*GatewayImpl` 归 infrastructure/{biz}/gateway/，infrastructure 因此**不再依赖 application 构件**——Maven 层面也不声明）；设计文档业务语义约定（如 @JSONField 的 fastjson 冲突）：推荐改 Jackson 等价注解保持禁令；确需原样保留则显式声明取舍并写进交付说明。
**基类归属**：ApplicationCmdService/ApplicationQueryService 等框架标记接口归 **common**（框架基类层）——facade 只准依赖 common，放 facade 根包虽不违规但会让实现方多一层传递依赖。
**模块命名**：入站 web 契约模块统一命名 `adapter`，禁用 interfaces/web/api 等别名——模块名是架构语言，别名会让依赖表与机器规则对不上号。
**规则本身即文档**：新增分层规则先改测试与 import-control，再改代码。
**换包根时五处同步**（漏一处规则静默失效，本清单为唯一权威，逐项改完打勾留痕）：① import-control.xml 的根 `pkg` 属性**与全部 disallow/regex 行包名**（注意两种形态：字面量行与 `regex="true"` 行的 `\.` 转义——sed 直换会产出欠转义正则，逐行核对反斜杠数）② spotbugs excludes.xml 的**全部包名正则**（通配、测试包、Value|Aggregate、Controller）③ ArchitectureTest 的包路径**与其内部放行的第三方包白名单**（如 jackson annotation）④ pitest `targetClasses`（本工程 pitest 配置）⑤ ArchUnit 规则里的 allowed-packages 常量。——漏 ④ 的症状是 `No mutations found` 静默假绿。**完成判据**：若更换过包根，`grep -rn "example" config/ <ArchitectureTest路径> <含pitest的pom>` 零命中（用旧包根最独特的词根做探针，任意转义形态都躲不过）；若沿用模板包根 com.example.ddd 则标注"沿用模板包根，无需换"，该判据不适用

## 2. 命名与分包规约（见名知层，ArchUnit 机器守护）

同类型同后缀、同角色同子包——看类名就知道它是什么、看包名就知道它在哪层。禁止一堆类平铺在一个包下。

**类型命名尾缀统一表**：

| 类型 | 后缀 | 示例 | 位置 |
|------|------|------|------|
| 聚合根 | `*Aggregate` | `BorrowAggregate` | domain/{biz}/model/aggregate/ |
| 实体 | `*Entity` | `BorrowItemEntity` | domain/{biz}/model/entity/ |
| 值对象 | `*Value` | `IsbnValue` | domain/{biz}/model/value/ |
| 领域参数对象 | `*Param` | `BorrowCreateParam` | domain/{biz}/model/param/ |
| 领域计算结果 | `*Result` | `FineCalculateResult` | domain/{biz}/model/result/ |
| 领域服务 | `*DomainService` | `FineDomainService` | domain/{biz}/service/ |
| 仓储接口 | `*Repository` | `BorrowRepository` | domain/{biz}/repository/ |
| 出站端口（ACL 接口） | `*Gateway` | `SmsGateway` | domain/{biz}/gateway/ |
| 应用服务接口（写/读） | `*AppService` / `*QueryAppService` | `BorrowAppService` | facade/{biz}/ |
| 请求 DTO | `*ReqDTO` | `BorrowCreateReqDTO` | facade/{biz}/req/ |
| 响应 DTO | `*ResDTO` | `BorrowDetailResDTO` | facade/{biz}/res/ |
| 场景编排（应用服务实现） | `*AppServiceImpl` | `BorrowAppServiceImpl` | application/{biz}/scenario/ |
| 对象映射 | `*Assembler` / `*Converter` | — | application/{biz}/assembler/、infrastructure/{biz}/converter/ |
| 仓储实现 | `*RepositoryImpl` | `BorrowRepositoryImpl` | infrastructure/{biz}/repository/ |
| 持久化对象 | `*PO` | `BorrowPO` | infrastructure/{biz}/mysql/po/ |
| 出站端口实现 | `*GatewayImpl` | `SmsGatewayImpl` | infrastructure/{biz}/gateway/ |
| 入站控制器 | `*Controller` | `BorrowController` | adapter/{biz}/controller/ |

- 具体类后缀与 common 基类族对齐：`BaseAggregateRoot`/`BaseValue`/`BaseParam`/`BaseResult`。
- `*ReqDTO`/`*ResDTO` 以 DTO 结尾，命中 p3c POJO 族机器约束（包装类型/禁字段默认值/必覆写 toString）；`*Value`/`*Aggregate`/`*Entity` 命中 spotbugs excludes.xml 的 CT_CONSTRUCTOR_THROW 排除（构造即校验是领域建模约定）。`*PO` 不在 p3c POJO 后缀白名单内，其纪律靠 Converter 收口。
- 枚举不强制后缀，按可见性归位：跨层共享枚举在 model 模块（Serializable），仅契约用枚举在 facade/{biz}/enums/。

**子分包结构**（每层模块内先按业务域 {biz} 分包，域内按角色子分包）：

```
domain/{biz}/          model/{aggregate,entity,value,param,result}/ + service/ + repository/ + gateway/
application/{biz}/     scenario/ + assembler/
facade/{biz}/          req/ + res/ + enums/
infrastructure/{biz}/  repository/ + mysql/{po,mapper}/ + converter/ + gateway/
adapter/{biz}/         controller/
```

**机器守护**：子包归属与命名尾缀当场翻译成 ArchUnit 规则（如 `..domain..model.aggregate..` 内类必须 `*Aggregate` 结尾、`*Gateway` 接口必须在 `..domain..gateway..` 包、`*Controller` 必须在 `..adapter..controller..` 包）——规约不进可执行测试等于没规约；翻译不了的（如"枚举不强制后缀"）保持约定并在此注明。

## 3. 子域盘点（先盘点再动工）

{biz} 分包管"是谁"，子域分类管"投多少"——核心/通用/支撑是贴在业务域上的战略标签，**进本表，不进包路径**（分类会漂移：支撑域可能变核心域；包结构扛不动易变判断，重分类只改本表一行，代码零 churn）。

| 业务域 {biz} | 子域类型 | 建模策略 | 门禁/流程档位 |
|---|---|---|---|
| {示例：borrow} | 核心域 | 全战术 DDD：聚合根/值对象/领域服务 | TDD 强制 + jacoco 抬阈值 + pitest 覆盖 |
| {示例：notify} | 支撑域 | 允许降级为事务脚本/简单 CRUD（仍过同一分层） | 标准阈值 |
| {示例：sms} | 通用域 | 优先外采，收敛为 `*Gateway` 防腐契约 + 薄模型 | 重点在 Gateway 集成测试 |

使用规则：
- 新增业务域先在 SOP 第 0 步登记本表，再动工
- 通用域的标准归宿是 domain/{biz}/gateway/ 的 `*Gateway`——短信/支付/认证等商品化能力，域内基本不剩模型
- 分类稳定且需独立演进/部署时，升级载体是独立 Maven 模块/服务，不是包名前缀
- 本表是战略判断的约定载体（无法机器化，铁律 4 的翻译不了分支）；差异化档位落地为 per-module jacoco 阈值与 pitest 触发范围时才进构建

## 4. 开发模式选型（写代码前先决策）

| 需改状态？ | 有规则建模？ | 模式 | 业务逻辑位置 |
|---|---|---|---|
| 是 | — | 写模式 | 聚合根/实体方法 |
| 否 | 聚合根承载 | 规则+计算 | 聚合根 matchRule/calculate |
| 否 | 纯查询 | 读模式 | QueryAppService 直查仓储 |
| 否 | 无聚合根 | 纯计算 | DomainService（不需要 Repository） |

## 5. TDD 工作法（默认开发方式）

不写没有失败测试护体的业务代码。节奏：**红**（先写失败测试，跑一次确认它按预期失败——没红过的测试不可信）→ **绿**（最小实现让测试通过）→ **重构**（测试保持绿的前提下清理）。

测试分层与落位：

| 层 | 测试类型 | 落位 | 约束 |
|---|---|---|---|
| domain | 纯单测 | 同模块 src/test | 不启动 Spring、不碰 DB/网络 |
| application | 编排单测 | 同模块 src/test | mock Repository/Gateway，验证编排顺序与异常转 ResultDO |
| infrastructure | 集成测试 | test 模块 | H2/测试替身，验证 SQL 与转换 |
| 全链路 | *IT | test 模块 | failsafe 触发 |

机器兜底：jacoco per-module 阈值让"没测试"直接挂构建；pitest 变异测试验证测试不是摆设。测试先于实现存在，才能证明测试真的在测这段代码——先写实现再补测试，补的往往是"让代码通过"的测试，不是"验证行为"的测试。

## 6. 新增业务域 SOP（测试先行）

每一步先写失败测试再写实现（红→绿→重构，见『TDD 工作法』）：

0. **子域盘点**：在『子域盘点』表登记 {biz} 的类型与档位——核心域全战术 DDD，支撑域可降级，通用域优先收敛为 Gateway
1. **model**：跨层共享枚举（Serializable）
2. **domain**：先写聚合根/值对象行为单测 → 实现 model/{aggregate,entity,value,param,result} + repository/ 仓储接口 + gateway/ 出站接口（`*Gateway`，出入参用 domain 模型——禁返回 facade DTO（domain 不依赖 facade，ImportControl 直接失败），禁泄露第三方 SDK 类型（防腐意义所在））+ service/ 领域服务
3. **facade**：AppService(写)/QueryAppService(读) 接口 + req/ 下 `*ReqDTO`、res/ 下 `*ResDTO`（一方法一set，check() 自校验）
4. **application**：先写 scenario 编排单测（mock Repository/Gateway）→ 实现 scenario（check→编排→装配，异常转 ResultDO 不外抛）+ assembler 转换（Gateway 返回的 domain 模型 → facade DTO）
5. **infrastructure**：先写集成测试 → RepositoryImpl + mysql/{po,mapper} + converter + gateway/ 下 `*GatewayImpl`（调外部服务，防腐裁剪在实现内完成）
6. **adapter**：controller 只做参数转换 + 调 AppService
7. **test**：补全链路集成测试（*IT）。⚠️ 若开启测试源扫描，`*IT` 会撞 p3c TestClassShouldEndWithTestNamingRule——改名 `*IntegrationTest` 并配 failsafe includes，或对该规则做带理由的精确排除；涉及新分层规则时更新 ArchitectureTest

每步 `mvn compile -q`，全部完成 `mvn clean verify`。

## 7. 编码规范（机器强制项均标注执行者）

- **注释**：类/方法/枚举常量 Javadoc 强制（checkstyle MissingJavadoc*；**字段 Javadoc 强制**（执行者：checkstyle JavadocVariable）；toString/hashCode/equals 同样要求 Javadoc（可 `/** {@inheritDoc} */` 快捷））；**标签齐全**——@param/@return 缺失构建失败（@throws 检查默认关闭，仅建议写），泛型类必须 `@param <T>`；@Override 不豁免（覆写方法可写 `/** {@inheritDoc} */` 快捷过）；类带 @author（p3c ClassMustHaveAuthorRule），**禁 @date 等非标准标签**（p3c 示例带 @date 但只校验 @author；checkstyle JavadocType 会把 @date 判"未知标签"直接构建失败）；**声明前的注释**必须 Javadoc 格式（p3c CommentsMustBeJavadocFormat 只查声明前：用 `/** */`，禁 `//xxx` 与 `/*xxx*/`，方法体内行注释不判）
- **禁内部类**（ArchUnit）；**禁业务包（com.* 族）行内全限定名**——规则正则限定 com.* 前缀（执行者：checkstyle RegexpSinglelineJava，已随附配置——ignoreComments 豁免注释行 + format 负向后顾排除 import 行；9.3 无 ignorePattern 属性，可阴性验证）；字段显式 private（checkstyle VisibilityModifier）
- **圈复杂度 >10 / if 嵌套 >2 层构建失败**（checkstyle）——用卫语句提前返回、拆方法；聚合根写方法"校验+改状态"天然超限，按字段组拆 `validateXxx` 私有方法（单方法校验分支 ≤7）；工厂模式建聚合根字段进全量参数构造器（否则 UWF_FIELD_NOT_INITIALIZED 连挂）
- **方法体不超过 80 行**（执行者：p3c MethodTooLongRule，ali-other 已含）超长拆方法
- **同一字符串字面量（长度≥3）同文件出现 ≥4 次提常量**（PMD AvoidDuplicateLiterals，首建即挂）
- **if 条件中的字面量一律提常量**（PMD AvoidLiteralsInIfCondition——连 `1` 也禁；该规则只扫 IfStatement，**三元/实参/初始化不查**——需覆盖三元时写码自觉提常量，属未机器化约定）；if/三元条件里 `&&`/`||` 合计 ≤1（p3c AvoidComplexCondition，复杂判断提取布尔方法）；禁 `!(关系/相等表达式)` 取反写法（p3c AvoidNegationOperator）
- **POJO（\*DO/\*DTO/\*VO/\*BO 后缀，含 ResultDO 等基类；后缀匹配大小写敏感**——`BaseDto` 不命中、`BorrowCreateReqDTO` 命中）：字段用包装类型（boolean→Boolean）、字段声明不带初始化器（禁默认值）、必须覆写 toString（p3c POJO 族）；HashMap/ConcurrentHashMap 创建时指定容量（p3c CollectionInitShouldAssignCapacity **仅查这两种**，ArrayList/HashSet 不查）。Serializable 类（含 Field 族）的集合字段一律**接口声明+实现初始化**（`List<X> = new ArrayList<>()`）——NonSerializableClass 只查具体类字段（checkAbstractTypes 默认 false，泛型/接口豁免），直接声明 ArrayList/HashSet 会撞 PMD LooseCoupling
- **禁止裸判空/裸 equals**（执行者：checkstyle RegexpSinglelineJava ×2，已随附配置）：`== null`/`!= null` 一律改写——字符串 `StringUtils.isBlank/isNotBlank`（commons-lang3）、集合/Map `CollectionUtils.isEmpty/isNotEmpty`（commons-collections4）、纯对象 `Objects.isNull/nonNull`（JDK）；`x.equals(y)` 裸调用同禁（NPE 风险），改 `Objects.equals(a, b)` 或 `StringUtils.equals`（负向后顾白名单 Objects/StringUtils/ObjectUtils/Arrays；变量名以白名单词结尾会被误放，属已知豁免面）。commons-lang3/commons-collections4 由 common 模块引入、版本进父 pom dependencyManagement 收敛——规约只堵不疏等于没规约，替代 API 必须先在场
- **禁用三目表达式**（执行者：PMD XPath 自定义规则 NoTernaryExpression，ruleset.xml 已随附）：改 if/else 配合卫语句；checkstyle 主线无三目检查，故走 PMD XPath（`//ConditionalExpression`）——阴性探针 `int x = flag ? 1 : 2;` 必须咬人
- **优先 JDK8 流式与 lambda**（约定项，无机器执行者）：替代显式 for 循环与匿名内部类——"这段循环能否流式化"无法静态判定，翻译不成可执行规则（铁律 4 的翻译不了分支）；代理方案 = code review 把关 + 既有禁内部类 ArchUnit 规则间接压缩匿名内部类空间
- **完整机器规则面** = 本工程 `config/` 五份配置（checkstyle.xml、import-control.xml、ruleset.xml、excludes.xml、suppressions.xml）：本节未列但构建报出的规则按『门禁失败怎么读』处理，口径冲突以 config/ 配置为准。
- **Serializable 继承链逐层声明 `serialVersionUID` 并写 Javadoc**（PMD MissingSerialVersionUID——extends BaseDto 的每个 DTO 也命中，首建即挂；字段 Javadoc 同时满足 checkstyle，示例 `/** serialVersionUID。 */`）
- **异常与循环尾**："异常转 ResultDO"用具体异常多 catch（如 `catch (BizException | IllegalArgumentException ex)`）——PMD AvoidCatchingGenericException **连 RuntimeException 也禁**（规则描述原文列举，三线实测；design 类目单规则引入）；catch 重抛新异常必须带原因为 cause（PMD PreserveStackTrace）；循环体最后一条语句禁 break/continue/return（PMD AvoidBranchingStatementAsLastInLoop）
- **日志**：动态拼接的日志参数会撞 find-sec-bugs **CRLF_INJECTION_LOGS**（如 logger.error(userInput)）——**消毒/校验才有效，参数化占位对 JUL+findsecbugs 1.12 组合无效**（实测）；System.out.println 撞 PMD SystemPrintln，改用日志框架（两规则会互咬同一段代码，先改 println 再治 CRLF）
- **命名**：方法/变量 lowerCamelCase——类名后缀 PO/DAO 合规但方法/变量名白名单不含 PO（`toPO`/`bookPO` 违规 → `toPo`/`bookPo`，p3c LowerCamelCaseVariableNamingRule）；**字段名不得与同类任一方法名相同**（含静态工厂：`success` 字段撞 `success()` 即违规，PMD AvoidFieldNameMatchingMethodName）
- **domain 层**（约定项，无机器执行者——落地时当场翻译为可执行规则，翻译不了的写明原因与代理方案）：禁设计模式（分支 if/else 内聚领域对象）、聚合根写方法=校验+改状态
- **转换分工**（约定项，可翻译为 ArchUnit 包规则）：Assembler（application）与 Converter（infrastructure）不得混用，全静态无状态

## 8. 门禁失败怎么读

| 失败来源 | 报告位置 | 处理方式 |
|----------|----------|----------|
| ArchUnit | surefire 输出 | 依赖方向违规 → 重构代码，禁止为过测试删规则 |
| checkstyle | 控制台 + target/checkstyle-result.xml | 按行号修代码 |
| PMD/p3c | target/pmd.xml | 按规则名修代码 |
| SpotBugs | target/spotbugsXml.xml | 真缺陷修代码；误报在 excludes.xml 加带理由的精确排除 |
| 集成测试 | failsafe 输出 | 修业务代码 |

**防作弊红线**：禁止删除/放宽门禁规则、注释测试、加 skip 参数来"让 build 变绿"。仅当规则与其引用的官方文档语义不符时才可改规则，且交付说明须附出处链接。

**红旗自检（出现以下念头立即停下找根因）**："这规则误报，先注释掉" / "阈值先调低过门禁，回头再抬" / "这个测试本来就不稳，skip 掉" / "加 -Dxxx.skip 让 CI 先绿" / "探针先删，回头再补"。

**合理化对照**：

| 说辞 | 正路 |
|------|------|
| "规则误报" | 走 excludes.xml 精确排除 + 写理由，不走删规则 |
| "先绿后补" | 门禁口径后补 = 永不补；改代码；仅官方文档语义不符时改规则并附出处链接 |
| "这个测试不稳" | 修测试根因；确需隔离用 @Disabled + 工单号 + 复查期限 |
| "时间太紧" | 时间盒内降交付范围（标注未验证项），不降门禁 |

## 9. 按需门禁

```bash
# OWASP 依赖漏洞扫描（密钥用环境变量；首次下载 NVD 20 分钟+）
export NVD_API_KEY=<key> && mvn verify -Psecurity-scan

# pitest 变异测试（从根目录全反应堆触发，勿用 -pl；命令必须带版本——按 JDK 线取 {pitest.version}：
# JDK8 线=1.9.x，JDK17/21 线=1.30.x，不带版本解析到最新线会在 JDK8 上 UnsupportedClassVersionError）
mvn test-compile org.pitest:pitest-maven:{pitest.version}:mutationCoverage
```

覆盖率：聚合报告 `{test模块}/target/site/jacoco-aggregate/index.html`（含 IT 覆盖——需 IT 覆盖三件套：prepare-agent-integration 显式 propertyName=jacoco.it.argLine + failsafe argLine=@{jacoco.it.argLine} + 测试集中模块 report-aggregate，分布于父 pom 与测试集中模块 pom）；per-module 阈值在模块有同模块单测后自动生效。
