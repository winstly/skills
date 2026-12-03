# 前端门禁版本矩阵（快照：2026-12-03，npm view 实测）

> **铁律 1**：本表是带日期的快照，接入前必须用 `scripts/fetch_latest_versions.sh` 复验。前端大版本漂移快，超过 3 个月的快照按过期处理。

## 公共层（框架无关）

| 包 | 快照版本 | 角色 | 配套约束 |
|----|---------|------|---------|
| eslint | 10.16.0 | 逻辑门禁 | flat config 唯一形态；与 @eslint/js 同主版本 |
| @eslint/js | 10.0.1 | 官方推荐规则集 | 与 eslint 同主版本 |
| typescript | 7.0.2 | 类型底座 | 与 typescript-eslint/vue-tsc 配套核对 |
| typescript-eslint | 8.74.0 | TS 规则集 | 声明支持的 eslint/ts 范围以其官方 README 为准（换大版本必查） |
| prettier | 3.10.1 | 格式化 | 与 eslint-config-prettier 配套 |
| eslint-config-prettier | 10.1.9 | 关 ESLint 格式规则 | config 数组必须放最后 |
| stylelint | 18.2.0 | CSS 逻辑规则 | 16+ 无内置 stylistic 规则——格式归 Prettier |
| stylelint-config-standard | 41.1.0 | CSS 推荐规则 | 与 stylelint 主版本配套 |
| postcss-html | 2.0.1 | SFC `<style>` 解析 | .vue 必需（React 工程纯 CSS 可省） |
| dependency-cruiser | 18.9.0 | 分层守护 | 必配 tsConfig 解析 alias |
| vitest | 5.1.2 | 测试运行器 | 与 @vitest/coverage-v8 同主版本 |
| @vitest/coverage-v8 | 5.1.2 | 覆盖率 provider | 与 vitest 同主版本 |
| jsdom | 31.0.1 | 组件测试环境 | — |
| lint-staged | 17.6.3 | 暂存文件检查 | 与 simple-git-hooks 配套 |
| simple-git-hooks | 2.14.0 | git 钩子安装 | postinstall 写 .git/hooks——--ignore-scripts 会静默跳过 |
| audit-ci | 7.1.0 | 依赖漏洞门禁 | `--omit=dev` 防 devDeps 噪音 |
| @playwright/test | 1.65.2 | E2E（按需） | 浏览器二进制另装 `npx playwright install` |
| @stryker-mutator/core | 10.1.1 | 变异测试（手动） | 与 vitest-runner 同主版本 |
| @stryker-mutator/vitest-runner | 10.1.1 | Stryker 的 vitest 适配 | 与 core 同主版本 |
| npm | 12.2.3 | 包管理器地板 | packageManager 字段锁定 |
| node（engines 地板） | >=22 | Node 运行时地板 | 工程决策值（非 registry 包），与 `assets/common/package-snippet.json` 的 `engines.node` 同步维护；机器执行靠 `.npmrc` 的 `engine-strict=true`（缺则只警告不拒绝） |

## 构建工具线（不设限——门禁 10/12 与构建工具无关）

| 包 | 快照版本 | 角色 | 配套约束 |
|----|---------|------|---------|
| vite | 8.4.1 | 构建载体（新工程默认） | 与框架插件配套 |
| webpack | 5.113.0 | 构建载体（存量线） | 保留原 dev/build，仅串 type-check |
| webpack-cli | 7.3.1 | webpack 命令行 | 与 webpack 主版本配套 |
| jest | 30.5.2 | 覆盖率门禁存量等价物 | 必配 coverageThreshold 否则假门禁 |
| ts-jest | 29.4.15 | Jest 的 TS 转换 | 与 jest 主版本配套 |
| @vue/vue3-jest | 29.2.6 | Jest 的 Vue SFC 转换 | 与 jest 主版本配套 |

其他构建工具（rsbuild/rollup/Next 等）同原则适配：verify 聚合脚本不变，只有 dev/build 脚本接线与别名配置位置随工具变。

## Vue 线

| 包 | 快照版本 | 配套约束 |
|----|---------|---------|
| vue | 3.5.46 | 载体 |
| vue-tsc | 3.3.14 | 与 typescript 主版本配套（换 TS 大版本必实测） |
| eslint-plugin-vue | 10.13.0 | 与 eslint 主版本配套；flat/ 前缀配置 |
| @vitejs/plugin-vue | 6.1.1 | 与 vite 主版本配套 |
| @vue/test-utils | 2.6.0 | 组件测试 |
| pinia | 4.1.0 | 状态层（骨架可选） |

## React 线

| 包 | 快照版本 | 配套约束 |
|----|---------|---------|
| react | 19.3.1 | 载体 |
| eslint-plugin-react | 7.37.5 | flat config 用 `react.configs.flat.recommended` |
| eslint-plugin-react-hooks | 7.1.1 | hooks 规则（exhaustive-deps 是高频咬人项） |
| @vitejs/plugin-react | 6.3.1 | 与 vite 主版本配套 |
| @testing-library/react | 16.3.3 | 组件测试 |

## 大版本漂移警示（都真实发生过，接入时以官方迁移指南为准）

- **ESLint 9**：`.eslintrc.*` 废弃，flat config 成为默认——旧配置文件静默不读
- **Stylelint 15→16**：内置 stylistic（格式）规则废弃后移除——老配置里的 indent/color-hex-case 等直接失效
- **TypeScript 大版本**：vue-tsc/编辑器插件链必须同步验证，`--noEmit` 行为随版本收紧
- **Vitest 大版本**：coverage 配置形态与 provider 拆包方式漂移过（thresholds 位置、provider 独立包）
- **eslint-plugin-react**：flat config 支持是后加的（`configs.flat.*`），老写法在 flat 下不生效

## 复验方法

```bash
# 1. 全量最新版（接入/升级前必跑）
bash scripts/fetch_latest_versions.sh

# 2. 配套核对：查该包 README/peerDependencies 声明的支持范围
npm view typescript-eslint peerDependencies
npm view eslint-plugin-vue peerDependencies

# 3. 换大版本：官方迁移指南逐条过 breaking changes（官网 curl 抓取，查不到标"未能验证"）
```
