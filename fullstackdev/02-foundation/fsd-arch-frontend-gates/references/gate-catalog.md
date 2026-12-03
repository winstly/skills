# 前端 12 门禁目录 — 配置要点 / 假门禁清单 / 阴性探针配方

> 集成与排障时读。每条"已知坑"都是假门禁高发区——配置存在不等于门禁生效（铁律 2）。

## 假门禁检测清单（全表逐行过，一行不漏）

| # | 假门禁形态 | 检测法 |
|---|-----------|--------|
| 1 | `verify` 脚本用 `;` 串联命令 | 前面全挂也显示成功——必须 `&&` 串联，或 npm-run-all 的 `run-s` |
| 2 | lint 脚本带 `--fix` 当门禁 | fix 改完文件就 exit 0，违规被静默吞掉——verify 用不带 --fix 的 `lint` |
| 3 | ESLint 未设 `--max-warnings 0` | 默认警告不失败，警告海=假绿 |
| 4 | ESLint files glob 不含 `**/*.vue`（或 React 工程漏 `**/*.tsx`） | SFC/TSX 静默漏扫；实证 `eslint --print-config src/App.vue` |
| 5 | flat config 时代残留 `.eslintrc.*` | ESLint 9+ 只读 `eslint.config.js`——旧文件存在会误导维护者以为它生效 |
| 6 | `eslint-config-prettier` 没放 config 数组最后 | Prettier 与 ESLint 格式规则互咬，同一行两个工具打架 |
| 7 | Stylelint 对 `.vue` 缺 `customSyntax: postcss-html` | SFC `<style>` 块静默漏扫 |
| 8 | Stylelint 16+ 还在配 stylistic 规则（indent/颜色写法等） | 内置格式规则已移除——格式归 Prettier，Stylelint 只管逻辑规则 |
| 9 | `.vue` 用 `tsc --noEmit` 做类型检查 | tsc 不解析 SFC——Vue 线必须 `vue-tsc`，React 线 `tsc` 才够 |
| 10 | coverage thresholds 写了但 verify 没跑 `--coverage` | 阈值从未被求值；且 provider 包（@vitest/coverage-v8）没装会运行时才炸 |
| 11 | depcruise 没配 `tsConfig` | path alias（@/）解析失败 → 规则匹配 0 个模块 → "0 violations" 假绿；实证故意跨层 import |
| 12 | lint-staged 配了但钩子没装 | simple-git-hooks 靠 postinstall 写 `.git/hooks/`——跳过 scripts 的安装（--ignore-scripts）后钩子不存在；实证 `ls .git/hooks/pre-commit` + 带违规文件真提交一次 |
| 13 | `engines` 写了但 `.npmrc` 缺 `engine-strict=true` | npm 默认只警告不拒绝，版本地板形同虚设 |
| 14 | 多个 lockfile 并存（npm+pnpm 混用痕迹） | 依赖解析漂移，"我这能跑"经典源头——删到只剩一个 |
| 15 | `npm audit` 全量跑被 devDependencies 噪音淹没 | 生产漏洞被开发依赖噪音稀释 → `audit-ci --omit=dev` 或分级 |
| 16 | Prettier 无 ignore 文件 | 格式化 dist/coverage/lockfile，verify 永远红或 diff 噪音海 |
| 17 | Jest 工程只开 collectCoverage 没配 coverageThreshold | 覆盖率报告有了但阈值从未卡——等价物必须配 `coverageThreshold.global` 四维 |

## 各门禁要点与探针配方

### 1. 包管理收敛（对标 enforcer）
- 三件套：`packageManager` 字段（corepack 锁定包管理器版本）+ `engines` + `.npmrc` 的 `engine-strict=true`；lockfile 必提交，CI 用 `npm ci`（不是 `npm install`——ci 严格按 lockfile 装，lockfile 与 package.json 不一致直接失败）
- **探针**：engines 临时改成不可能满足的版本（如 `node: ">=99"`）→ `npm install` 应 EBADENGINE 失败；恢复

### 2. TypeScript 类型检查（对标 compiler）
- `strict: true` 是底线（strictNullChecks 是前端版"裸判空门禁"）；`noUncheckedIndexedAccess` 建议开
- Vue 线：`vue-tsc --noEmit`（tsc 不解析 SFC）；React 线：`tsc --noEmit`
- **探针**：`const x: number = 's'`（写在 .vue 的 `<script setup lang="ts">` 里才能验证 vue-tsc 真的在扫 SFC）→ type-check 失败；清除

### 3. ESLint（对标 checkstyle/p3c/pmd）
- ESLint 9+ 唯一配置形态是 flat config（`eslint.config.js`）；`--print-config <file>` 是"规则真生效"的唯一权威判据（铁律 3）
- 三层叠加：`js.configs.recommended` + `typescript-eslint recommended` + 框架插件（vue: `pluginVue.configs['flat/recommended']`；react: react + react-hooks）+ **最后** `eslint-config-prettier`
- 类型感知规则（如 no-floating-promises）需 `parserOptions.project` 指向 tsconfig——开了慢但抓得深，迁移模式可先不开
- **探针**：`debugger;` 语句 → `no-debugger` 报错含规则名；`.vue`/`.tsx` 文件里各打一次（验证 glob 覆盖）

### 4. Prettier（格式化）
- verify 里用 `prettier --check .`（`--write` 是修复不是检查）；配 `.prettierignore`（dist/coverage/lockfile/自动生成文件）
- 与 ESLint 职责切分：Prettier 管格式，ESLint 管逻辑——靠 `eslint-config-prettier` 关冲突（清单 #6）
- **探针**：把一个文件缩进/引号改乱 → `format:check` 报该文件；恢复

### 5. Stylelint（CSS 逻辑规则）
- `stylelint-config-standard` 管逻辑（重复选择器/未知属性/无效 hex）；**stylistic 已移除**（16+），格式归 Prettier
- `.vue` 必须 `overrides` + `customSyntax: 'postcss-html'`（清单 #7）；SCSS 工程加 `postcss-scss` + `stylelint-config-standard-scss`
- **探针**：同一文件写两个相同选择器 → `no-duplicate-selectors` 报错；`.vue` 的 `<style>` 里打同样探针（验证 SFC 覆盖）

### 6. EditorConfig（编辑器层）
- **诚实标注：它不是构建门禁**——没有 exit code，管的是"人打开文件时的编辑器行为"。价值=减少 Prettier 修复量，不替代任何门禁
- **探针**：无机器探针；验证方式=换编辑器打开文件确认缩进/换行符行为（交付说明里如实写"非构建门禁，未机器验证"）

### 7. dependency-cruiser（对标 ArchUnit + import-control）
- 分层铁律的机器执行者：页面层 → 组件/组合式 → store → service → types/utils，单向依赖 + 无环；配置见各框架线 `.dependency-cruiser.cjs`
- 必配 `options.tsConfig`（alias 解析，清单 #11）；`depcruise src --config` 进 verify
- 与 ESLint 的分工：depcruise 管模块间方向（字节码级权威，对标 ArchUnit），ESLint 管文件内规则——也可以在 ESLint 加 `no-restricted-imports` 做源码层快速反馈（对标 import-control 双防线），二选一或都要
- **探针**：在 components/ 里 `import xxx from '@/services/xxx'` → 报 `components-stay-presentational` 违规；清除

### 8. Vitest / Jest + 覆盖率（对标 jacoco）
- **新工程默认 Vitest**（thresholds 写在 `coverage.thresholds`，lines/functions/branches/statements 四维；provider 与 vitest 同主版本）
- **存量 Jest 工程不强制迁 Vitest**——门禁等价即可（迁移是独立决策）：jest 配置加 `coverageThreshold: { global: { lines: 70, functions: 70, branches: 60, statements: 70 } }`，verify 串 `jest --coverage`；只开 `collectCoverage` 不配 threshold 是假门禁（清单 #17）
- Vitest 不依赖工程的构建工具——Webpack 工程新建测试也可用 Vitest（别名在 vitest.config 的 resolve.alias 里配，与工程 bundler 无关）；Jest 线别名配 `moduleNameMapper`
- 迁移模式：先跑一次拿实测基线，阈值从基线起步，收紧计划写进交付说明（对标 jacoco 基线起步）
- 组件测试：Vue 用 @vue/test-utils（Jest 线配 @vue/vue3-jest 转换 SFC），React 用 @testing-library/react；环境 jsdom
- **探针**：阈值临时抬到 100 → coverage 命令失败显示差距；恢复。删一个断言看测试变红（验证测试真在断言）

### 9. Playwright E2E（对标 failsafe，按需）
- 独立于 verify（浏览器重、慢）——进 CI 独立 job 或按需手动；`webServer` 配置自动起 dev server
- **探针**：断言一个不存在的选择器 → 超时失败；清除。按需门禁本轮未跑须在交付说明标注

### 10. 依赖漏洞（对标 owasp，按需/CI）
- `audit-ci --omit=dev --high`（生产依赖 high 以上才卡，避免 devDeps 噪音）；CI 必配，本地按需
- **探针**：临时 `npm i lodash@4.17.20`（已知 CVE）→ audit-ci 失败；移除探针依赖。需联网，离线环境标注未验证

### 11. lint-staged + git hooks（提交卡点左移）
- simple-git-hooks 的 `pre-commit: npx lint-staged`；钩子文件由 postinstall 写入 `.git/hooks/`——**装完必须 `ls .git/hooks/pre-commit` 实证**（清单 #12）
- lint-staged 只扫暂存文件，快；`--fix` 在这里是合理的（提交前自动修），与 verify 的"只查不修"不矛盾
- **探针**：改一个文件塞 `debugger;`，`git add && git commit` → 钩子拦截提交；清除探针文件

### 12. Stryker 变异测试（对标 pitest，手动触发）
- `@stryker-mutator/core` + vitest-runner；验证"测试不是摆设"——变异体存活率高=断言太水
- 耗时长，不进 verify；命令带版本意识（大版本配置格式有漂移，用前查官方迁移指南）
- **探针**：对示例函数跑一次 `stryker run`，产出 mutation score 报告即算过（对标 pitest 的"变异数口径"）；报告里 survived 突变逐条看是测试改进输入

## CI 接入要点

- CI 最小集：`npm ci` → `npm run verify` → `audit-ci --omit=dev`；E2E 独立 job
- CI 与本地同 Node 主版本（engines + CI 镜像 tag 对齐），否则"本地绿 CI 红"
- verify 全量分钟级；lint-staged 秒级——两层不互相替代：钩子管"别把垃圾带进仓库"，verify 管"交付前全量闭环"
