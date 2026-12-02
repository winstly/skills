# CLAUDE.md — 前端工程 AI 自迭代操作手册（模板）

> 用法：复制到目标工程根目录，替换 `{占位符}`。本文件是 AI Agent 在工程内迭代代码的协议，
> 也是给人类的工程规约速查。`{views|pages}`、`{composables|hooks}` 按框架线取词（Vue/React）。

## 0. 验证命令（每次修改后必须执行）

```bash
# 全量验证（类型+lint+格式+样式+分层+覆盖率），交付前必须全绿
npm run verify

# 单文件快速检查（迭代中间态）
npx eslint src/path/to/File.vue        # 或 .tsx
npx vue-tsc --noEmit                   # React 线用 npx tsc --noEmit

# 查看某文件最终生效的 ESLint 规则集（配置是否生效的权威判据）
eslint --print-config src/App.vue

# 本地开发（命令以工程实际构建工具为准：Vite=npm run dev；Webpack 存量工程用其原有脚本）
npm run dev
```

**闭环红线**：声称"完成"前必须贴出 `npm run verify` 的全绿输出。没跑验证的交付叫自嗨。

## 1. 分层依赖铁律（dependency-cruiser 机器强制）

| 层 | 允许依赖 | 明令禁止 |
|----|----------|----------|
| views/pages（路由页） | components/{composables\|hooks}/stores/services/types/utils | 被任何人 import（router 除外） |
| components（纯展示） | {composables\|hooks}/types/utils | services/stores/{views\|pages} |
| {composables\|hooks}（逻辑复用） | stores/services/types/utils | {views\|pages}/components |
| stores（共享状态） | services/types/utils | {views\|pages}/components/{composables\|hooks} |
| services（后端交互） | types/utils | 一切上层 |
| types/utils（共享底层） | 无 | 一切业务层 |

机器执行者：`.dependency-cruiser.cjs`（含 no-circular 无环 + no-orphans 死代码信号）。
**规则本身即文档**：新增分层规则先改 depcruise 配置，再改代码。
**迁移目录/改别名时三处同步**：`.dependency-cruiser.cjs` 的 path 正则、`tsconfig.json` 的 paths、测试配置的别名映射（Vitest 线 `resolve.alias` / Jest 线 `moduleNameMapper`）——漏第一处规则静默空转（0 violations 假绿）。

## 2. 命名与分包规约（见名知层）

| 类型 | 约定 | 示例 | 位置 |
|------|------|------|------|
| 路由页 | kebab-case 目录 + `index.vue`/`index.tsx` | `views/order-list/` | {views\|pages}/{域}/ |
| 组件 | PascalCase.vue / PascalCase.tsx | `OrderCard.vue` | components/{域}/ |
| 组合式逻辑 | `use*.ts` | `useOrderList.ts` | {composables\|hooks}/ |
| store | `use*Store` + `defineStore('{域}')` | `useOrderStore` | stores/ |
| 后端交互 | `*.ts` 按域分文件，函数动词开头 | `services/order.ts` 的 `fetchOrders` | services/ |
| 类型 | 按域 `.ts`，类型名 PascalCase | `types/order.ts` 的 `OrderVO` | types/ |
| 工具 | camelCase 纯函数 | `formatDate` | utils/ |
| 测试 | 与被测文件同目录 `*.spec.ts` | `useOrderList.spec.ts` | 同被测文件 |

**禁止一堆文件平铺在 src 根或单层目录**——按域子分包；新层出现先改 depcruise 再放代码。

## 3. 开发模式选型（写代码前先决策）

| 状态共享范围 | 逻辑复用？ | 落点 |
|---|---|---|
| 页面内 | — | 页面组件内 ref/reactive |
| 跨组件（同页） | 是 | {composables\|hooks} |
| 跨页面 | 是 | stores |
| 无状态纯展示 | — | components（props in / emits out） |
| 后端数据 | — | services（唯一允许发请求的地方） |

## 4. TDD 工作法（默认开发方式）

不写没有失败测试护体的业务逻辑。节奏：**红**（先写失败测试，跑一次确认按预期失败）→ **绿**（最小实现）→ **重构**（测试保持绿）。

测试分层与落位：

| 层 | 测试类型 | 工具 | 约束 |
|---|---|---|---|
| utils/services | 纯单测 | vitest | services 用 mock fetch/拦截器，不打真后端 |
| {composables\|hooks} | 组合式单测 | vitest + 框架工具 | 不挂载整页 |
| stores | 状态单测 | vitest + pinia/testing store | 断言状态迁移不断言实现细节 |
| components | 组件测试 | @vue/test-utils / @testing-library/react | 断言用户可见行为，不断言内部实现 |
| 全链路 | E2E（按需） | Playwright | 独立 job，不进 verify |

机器兜底：coverage thresholds 让"没测试"直接挂构建；Stryker 变异测试验证测试不是摆设。

## 5. 新增页面 SOP（测试先行）

每一步先写失败测试再写实现：

0. **定域**：页面归属的业务域，决定各层子目录
1. **types**：契约类型先行（后端 DTO 对齐）
2. **services**：先写契约测试（mock 响应）→ 实现请求函数
3. **stores/{composables|hooks}**：先写状态/逻辑单测 → 实现
4. **components**：先写组件测试（用户行为断言）→ 实现
5. **{views|pages}**：组装 + 路由注册
6. 每步 `npm run type-check`，全部完成 `npm run verify`

## 6. 编码规范（机器强制项均标注执行者）

- **禁 debugger / 限 console**（eslint no-debugger error / no-console warn）
- **禁显式 any**（eslint @typescript-eslint/no-explicit-any error）——类型逃生舱一律用 unknown + 收窄
- **组件 props 必须声明类型**（eslint-plugin-vue require-prop-types / React 线 TS 类型天然覆盖）
- **v-for 必须 key、禁 v-if 与 v-for 同元素**（eslint-plugin-vue essential 集，React 线对应 react/no-array-index-key 按需）
- **hooks 依赖数组完整**（React 线 react-hooks/exhaustive-deps error）
- **格式三件套交给 Prettier + EditorConfig**，Stylelint 只管 CSS 逻辑（重复选择器/未知属性）——不要在 ESLint/Stylelint 里配格式规则（会互咬）
- **后端请求只出现在 services/**（depcruise services-only-types-utils + components-stay-presentational 双向卡死）
- **约定项（无机器执行者，翻译不了的原因已注明）**：组件保持小而美（"多大算大"无法静态判定——代理方案：review + 单文件行数自觉）；样式用 scoped/CSS Modules 避免全局污染（代理方案：Stylelint 可加 selector 规则按需收紧）
- **完整机器规则面** = eslint.config.js + stylelint.config.cjs + .dependency-cruiser.cjs + vitest.config.ts 四份配置：本节未列但构建报出的规则按『门禁失败怎么读』处理，口径冲突以配置为准

## 7. 门禁失败怎么读

| 失败来源 | 报告位置 | 处理方式 |
|----------|----------|----------|
| vue-tsc/tsc | 控制台 | 按行列修类型；禁 as any 糊墙 |
| ESLint | 控制台（含规则名） | 按规则名修代码 |
| Prettier | --check 文件清单 | `npm run format` 修复后复验 |
| Stylelint | 控制台（含规则名） | 按规则名修样式 |
| depcruise | 文本报告（违规规则名+链路） | 依赖方向违规 → 重构代码，禁止为过门禁删规则 |
| Vitest coverage | 覆盖率表 + 差距 | 补测试，不降阈值 |

**防作弊红线**：禁止删除/放宽门禁规则、无理由 eslint-disable、降阈值、删测试、verify 里偷换 `--fix` 来"让 build 变绿"。确需豁免：单行 eslint-disable 必须带理由注释，且交付说明登记。

**红旗自检（出现以下念头立即停下找根因）**："这规则误报，先 disable 掉" / "阈值先调低回头再抬" / "先 --fix 混过去" / "这个测试本来就 flaky，skip 掉" / "探针先删，回头再补"。

**合理化对照**：

| 说辞 | 正路 |
|------|------|
| "规则误报" | 单行 disable + 理由注释 + 交付说明登记，不删规则 |
| "先绿后补" | 门禁口径后补 = 永不补；改代码 |
| "这个测试 flaky" | 修测试根因（异步等待/mock 泄漏）；确需隔离用 .skip + 工单号 + 复查期限 |
| "时间太紧" | 时间盒内降交付范围（标注未验证项），不降门禁 |

## 8. 按需门禁

```bash
# 依赖漏洞扫描（CI 必配；本地按需，需联网）
npm run audit:deps

# E2E（首次需 npx playwright install 装浏览器）
npm run e2e

# Stryker 变异测试（耗时长，手动触发；命令带版本——见 version-matrix）
npx stryker run
```
