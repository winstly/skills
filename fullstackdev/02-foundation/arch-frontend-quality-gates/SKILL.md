---
name: arch-frontend-quality-gates
description: Use when 用户要在前端工程（Vue/React/TS，Vite/Webpack 等构建工具，npm/pnpm/yarn）落地质量门禁(quality gate)/规范化：工程骨架、ESLint(flat config)、Prettier、Stylelint、EditorConfig、TypeScript 类型检查(vue-tsc/tsc)、dependency-cruiser 分层架构守护、Vitest/Jest 覆盖率门禁、Playwright E2E、依赖漏洞扫描(npm audit/audit-ci)、lint-staged+git hooks 提交卡点、Stryker 变异测试、版本收敛(packageManager/engines/lockfile)、存量前端项目加规范/加卡点/管起来、升级门禁版本、前端 CLAUDE.md 工程协议。涉及前端工程规范化、"管起来"类诉求也适用；不适用：纯组件/页面开发不提构建约束（纯开发任务）、后端 Java 工程（用 arch-java-quality-gates）、纯 UI 设计走查、Webpack/Vite 深度构建调优。
---

# 前端质量门禁体系落地

把一个前端工程（新建或存量）带入"门禁全绿、分层可机器守护、AI 可自迭代"的状态。方法论与 arch-java-quality-gates 同源：五条铁律、三模式、五阶段、假门禁检测、阴性探针。用户点名四件（ESLint/Prettier/Stylelint/EditorConfig）只是 12 门禁地图的子集——全量对标后端门禁体系。

## 五条铁律（全流程约束，定义以此处为准）

1. **版本禁止凭记忆**。前端生态漂移比 Java 更凶（ESLint 9 废 `.eslintrc` 转 flat config、Stylelint 16 删内置 stylistic 规则、TypeScript 大版本工具链重写都是漂移实例）。任何版本号必须 `npm view <pkg> version` 实时取（`scripts/fetch_latest_versions.sh` 批量），换大版本必读官方迁移指南。`references/version-matrix.md` 是**带日期的快照**，接入前必须复验。
2. **配置完成 ≠ 门禁生效**。每个门禁过**假门禁四问**：进了 npm scripts/CI 了吗？失败时 exit code 非 0 吗（ESLint 不设 `--max-warnings 0` 则警告海也放行）？故意违规一次它咬人吗？文件 glob/ignore 有没有静默漏扫（`.vue` 没进 ESLint files、Stylelint 缺 `postcss-html` 解析不了 SFC、`.vue` 用 `tsc` 而不是 `vue-tsc` 等于没查）？
3. **实证优先于文档**。"配置生效"的判据是工具自报：`eslint --print-config src/App.vue` 打出最终生效规则集、vitest 启动日志确认 coverage provider、`.git/hooks/` 里看到真实钩子文件——文档说"支持"不算数。
4. **规范必须机器化**。用户提出的每条编码规范，当场翻译成 ESLint/Stylelint/dependency-cruiser 可执行规则；翻译不了的说明原因并给代理方案。规范不进门禁等于没规范。
5. **闭环要证据**。交付以 `npm run verify`（聚合脚本，`&&` 串联——用 `;` 串联只看最后一个的退出码，前面全挂也显示成功）全绿输出为准；门禁报违规默认改代码不改规则；禁止为过门禁加无理由 `eslint-disable`/降阈值/加 ignore。

## 12 门禁地图（对标后端）

| # | 门禁 | 对标后端 | 默认/按需 | 配置载体 |
|---|------|---------|-----------|---------|
| 1 | 包管理收敛：packageManager+corepack、engines+.npmrc engine-strict、lockfile 必提交 | maven-enforcer | 默认 | package.json / .npmrc |
| 2 | TypeScript 类型检查（strict；Vue 线 vue-tsc，React 线 tsc） | compiler | 默认 | tsconfig.json |
| 3 | ESLint flat config（typescript-eslint + 框架插件） | checkstyle/p3c/pmd | 默认 | eslint.config.js |
| 4 | Prettier（verify 用 --check，禁 --write 冒充检查） | formatter | 默认 | .prettierrc.json |
| 5 | Stylelint（standard 配置 + postcss-html 解析 SFC） | CSS 专属（后端无对应） | 默认 | stylelint.config.cjs |
| 6 | EditorConfig（编辑器层统一——**诚实标注：不是构建门禁**，是防线最外层） | IDE 编码约定 | 默认 | .editorconfig |
| 7 | dependency-cruiser 分层依赖守护 + 无环 | ArchUnit+import-control | 默认 | .dependency-cruiser.cjs |
| 8 | Vitest（新工程默认）/ Jest（存量等价，不强制迁移）+ coverage thresholds | jacoco | 默认 | vitest.config.ts 或 jest 配置 |
| 9 | Playwright E2E | failsafe IT | 按需 | playwright.config.ts |
| 10 | 依赖漏洞 audit-ci / npm audit | owasp dependency-check | 按需（CI） | — |
| 11 | lint-staged + simple-git-hooks 提交卡点 | CI 卡点左移 | 默认 | package.json |
| 12 | Stryker 变异测试 | pitest | 手动触发 | stryker 配置 |

## 三种模式

| 模式 | 触发 | 关键差异 |
|------|------|---------|
| 新建 | 空目录/新工程 | 全量落地：骨架 → 门禁 → 文档，一次到位 |
| 迁移 | 存量代码接入 | **基线起步、渐进收紧**：ESLint 规则先 warn 后 error、覆盖率阈值从实测起步、depcruise 规则先覆盖能覆盖的目录；不重构业务代码 |
| 迭代 | 已有门禁体系 | 增量改造，流程见『迭代模式』 |

**边界（可观测判据）**：适用=用户要求构建/CI/提交环节卡住前端质量（"管起来/加规范/上卡点/做门禁"类诉求）；不适用=纯组件页面开发不提构建约束、后端工程、纯 UI 走查。

## 工作流（五阶段）

### 阶段 1：判定开发环境

```bash
node -v           # Node 版本（地板见 version-matrix engines 行）
ls <工作目录>      # 空目录=新建；有代码=迁移/迭代
cat package.json  # 框架判定：dependencies 含 vue → Vue 线；含 react → React 线；都无 → 纯 TS（取 common + 线内 ts 部分，框架插件不装）
                  # 构建工具判定：含 vite → Vite 线（新工程默认）；含 webpack/vue-cli-service/react-scripts → Webpack 线（存量为主）；
                  #   其他（rsbuild/rollup/next 等）→ 同原则适配：12 门禁中 10 个与构建工具无关，只有 dev/build 脚本接线和覆盖率载体受影响
ls *lock*         # 包管理器判定：package-lock.json→npm、pnpm-lock.yaml→pnpm、yarn.lock→yarn；无 lockfile=新建，corepack 启用 packageManager 声明的版本
```

- 包管理器以 lockfile 为唯一权威——npm/pnpm/yarn 混用会产生多个 lockfile，依赖解析漂移
- **构建工具不设限**：门禁体系不绑定 Vite——存量 Webpack 工程保留原 dev/build 脚本，只把 `type-check` 串进 build 前；覆盖率门禁存量 Jest 工程用 Jest 等价物（`coverageThreshold`，配置见 gate-catalog #8），**不强制迁 Vitest**（迁移是独立决策，不与门禁落地捆绑）
- Node 不够格：先解决运行时（nvm/独立目录安装，构建时临时指定，不擅改用户系统环境）

**完成判据**：Node 版本、框架线（vue/react/纯TS）、构建工具线（vite/webpack/其他）、包管理器、模式（新建/迁移/迭代）已明确并记录。

### 阶段 2：构建工程骨架

**新建模式**：按分层结构生成（Vue 词汇：`src/{views,components,composables,stores,services,types,utils,router}`；React 词汇：`src/{pages,components,hooks,stores,services,types,utils}`）——依赖方向铁律见 `assets/common/CLAUDE-template.md`『分层依赖铁律』表、机器强制见各线 `.dependency-cruiser.cjs`。基类先行（http 封装/Result 类型/异常类型/环境变量类型）→ 一个示例页面跑通"列表页 + 表单 + store + service"链路 → 分层守护同步落地。**结构规约同受铁律 4 约束（进 depcruise 可执行规则）。**

**迁移模式**：不重构业务代码。识别现有目录 → 映射到分层（映射不进来的保持原样，depcruise 规则先只覆盖能覆盖的）→ 基线扫描存量违规（`npm run lint` 等全量跑一遍，各类违规数量记录进交付说明作为基线）。

**完成判据**：`npm run type-check` 绿；新建模式示例链路就位；迁移模式存量违规基线数写入交付说明。

### 阶段 3：检索门禁适配版本（禁止凭记忆）

1. `bash scripts/fetch_latest_versions.sh` 拿全部门禁包最新版
2. 对照 `references/version-matrix.md` 选候选版本（配套约束：typescript-eslint 与 eslint 主版本配套、coverage provider 与 vitest 同主版本、vue-tsc 与 typescript 配套、eslint-plugin-vue/react 与 eslint 主版本配套）
3. 换大版本必读官方迁移指南（breaking changes 清单逐条过）
4. 查官方文档确认推荐配置形态（每条结论带来源，查不到标"未能验证"）

**完成判据**：12 门禁每个都有版本证据链（版本+来源+配套核对结论），未验证项已显式标注。

### 阶段 4：集成全部门禁

1. 复制 `assets/common/` 全部 + 所选框架线（`assets/vue/` 或 `assets/react/`）的配置到工程根；`package-snippet.json`（公共）与 `package-delta.json`（框架线）并入 package.json（scripts/devDependencies/engines/lint-staged/simple-git-hooks）；**dev/build 脚本按构建工具适配**——Vite 线用 delta 里的写法，Webpack 线保留原 dev/build 只把 `type-check` 串进 build 前，verify 聚合脚本不变；安装依赖并提交 lockfile
2. 按 `references/gate-catalog.md` 逐门禁核对：默认门禁（1-8、11）进 verify 聚合脚本，audit/E2E 进 CI 或按需，Stryker 手动触发
3. 全量 `npm run verify` 修到绿（**铁律 5**：修代码不改规则）。出现"阈值先调低/规则先 off/探针先删"念头 → 停下找根因（见 CLAUDE-template『门禁失败怎么读』）
4. **假门禁检测**：按铁律 2 四问 + gate-catalog 假门禁检测清单全表逐行给结果
5. **阴性测试**：每个新门禁打**阴性探针**（故意违规的最小代码）——确认失败且报错含规则名与文件位置，然后清除探针。**不咬人的门禁不叫门禁。** 各门禁探针配方见 gate-catalog 对应节。

**完成判据**：12 门禁的假门禁四问 + 全表逐行核对留痕；每个默认门禁阴性探针咬人后复绿（audit 需联网/E2E 需浏览器/Stryker 耗时长的，交付说明写"未验证+原因+补验触发条件"即算过）；`npm run verify` 全绿贴输出。**迁移模式放宽期例外**：warn 级规则以"报告检出探针违规"为咬人判据，收紧后恢复 exit 1 判据。

### 阶段 5：落地规范文档

交付两个文档（模板：`assets/common/CLAUDE-template.md`）：

1. **CLAUDE.md（AI 自迭代协议）**——验证命令、分层依赖铁律表、命名与分包规约、开发模式选型表、TDD 工作法、新增页面 SOP（测试先行）、编码规范（机器强制的标注执行者）、门禁失败怎么读、防作弊红线
2. **README.md（人类入口）**——快速开始、门禁清单表（版本+作用）、按需门禁用法

**完成判据**：CLAUDE.md/README 里每个命令逐一实跑并留输出。

## 迭代模式（对已有门禁体系的工程）

触发场景：升级门禁版本 / 增补新门禁 / 用户提出新编码规范。
流程：定位增量 → 版本复验（阶段 3）→ 集成（阶段 4 摘取）→ 阴性测试 → **文档同步**（CLAUDE.md/README 不同步 = 交付不完整）。
用户口头提的每条新规范走铁律 4 当场机器化。

## 交付物与验收判据

| 交付物 | 验收判据 |
|--------|----------|
| 可构建的工程（或改造后的存量工程） | `npm run verify` 全绿（贴输出） |
| 门禁配置文件全套落位 | 每个默认门禁至少一次阴性测试通过；`eslint --print-config` 实证生效规则集 |
| dependency-cruiser 分层守护 | 规则可执行且阴性探针咬人（跨层 import 被拦） |
| 覆盖率门禁 | thresholds 生效（抬阈值探针咬人）；迁移模式含基线与抬升计划 |
| 提交卡点 | `.git/hooks/` 有真实钩子文件；带违规文件 commit 被拦截实测 |
| CLAUDE.md + README | 其中命令全部可复跑 |
| 交付说明 | 版本均有出处（npm view 实时+配套核对）、未验证项已标注；迁移模式含基线违规数与收紧计划 |

## 资源索引

- `scripts/fetch_latest_versions.sh` — 全部门禁包 npm 最新版本批量检索（接入/升级选版本前跑）
- `references/gate-catalog.md` — 12 门禁配置要点、假门禁检测清单全表、阴性探针配方、已知坑（集成/排障时读）
- `references/version-matrix.md` — 版本快照（2026-12-03 实测）+ 配套约束 + 复验方法（选版本时读）
- `assets/common/` — 框架无关配置（prettierrc/stylelint/editorconfig/npmrc/package-snippet）与文档模板 CLAUDE-template.md
- `assets/vue/`、`assets/react/` — 框架线配置（eslint.config.js/vitest.config.ts/.dependency-cruiser.cjs/package-delta.json），按阶段 1 判定选用
- `evals/evals.json` — 回归用例（新建/迁移/迭代/新规范/触发/拒绝面，带 expectations）
