// DDD 风格前端分层依赖铁律的机器执行者 —— Vue 线（对标后端 ArchUnit + import-control）
// 方向：views → components/composables/stores → services → types/utils（单向，无环）
// 必配 options.tsConfig——缺了 alias（@/）解析失败，规则匹配 0 个模块，"0 violations" 假绿（清单 #11）
// 阴性探针：在 components/ 里 import '@/services/xxx' → 应报 components-stay-presentational
module.exports = {
  forbidden: [
    {
      name: 'no-circular',
      severity: 'error',
      comment: '模块环依赖直接失败（对标 ArchUnit slices beFreeOfCycles）',
      from: {},
      to: { circular: true },
    },
    {
      name: 'no-import-views',
      severity: 'error',
      comment: 'views 是路由页顶层，只允许 router 引用',
      from: { pathNot: '^src/router' },
      to: { path: '^src/views' },
    },
    {
      name: 'components-stay-presentational',
      severity: 'error',
      comment: 'components 保持纯展示：禁直连 services/stores/views（数据经 props/emits/composables 注入）',
      from: { path: '^src/components' },
      to: { path: '^src/(services|stores|views)' },
    },
    {
      name: 'composables-no-ui',
      severity: 'error',
      comment: 'composables 不得反向依赖 views/components',
      from: { path: '^src/composables' },
      to: { path: '^src/(views|components)' },
    },
    {
      name: 'stores-no-ui',
      severity: 'error',
      comment: 'stores 不得依赖 views/components/composables',
      from: { path: '^src/stores' },
      to: { path: '^src/(views|components|composables)' },
    },
    {
      name: 'services-only-types-utils',
      severity: 'error',
      comment: 'services（后端交互层）只准依赖 types/utils',
      from: { path: '^src/services' },
      to: { path: '^src/(views|components|composables|stores)' },
    },
    {
      name: 'types-utils-pure',
      severity: 'error',
      comment: 'types/utils 是共享底层，不依赖任何业务层',
      from: { path: '^src/(types|utils)' },
      to: { path: '^src/(views|components|composables|stores|services)' },
    },
    {
      name: 'no-orphans',
      severity: 'warn',
      comment: '孤儿模块（没人引用的文件）是死代码信号',
      from: { orphan: true, pathNot: ['\\.d\\.ts$', '^src/main\\.ts', '^src/router', '^src/App\\.vue'] },
      to: {},
    },
  ],
  options: {
    tsConfig: { fileName: 'tsconfig.json' },
    doNotFollow: { path: 'node_modules' },
    exclude: { path: '\\.(test|spec)\\.ts$' },
  },
}
