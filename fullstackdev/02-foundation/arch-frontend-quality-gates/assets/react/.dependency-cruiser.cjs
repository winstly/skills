// DDD 风格前端分层依赖铁律的机器执行者 —— React 线（词汇：pages/hooks，其余同 Vue 线）
// 方向：pages → components/hooks/stores → services → types/utils（单向，无环）
module.exports = {
  forbidden: [
    {
      name: 'no-circular',
      severity: 'error',
      comment: '模块环依赖直接失败',
      from: {},
      to: { circular: true },
    },
    {
      name: 'no-import-pages',
      severity: 'error',
      comment: 'pages 是路由页顶层，只允许 router/入口引用',
      from: { pathNot: '^src/(router|main\\.tsx|App\\.tsx)' },
      to: { path: '^src/pages' },
    },
    {
      name: 'components-stay-presentational',
      severity: 'error',
      comment: 'components 保持纯展示：禁直连 services/stores/pages（数据经 props/hooks 注入）',
      from: { path: '^src/components' },
      to: { path: '^src/(services|stores|pages)' },
    },
    {
      name: 'hooks-no-ui',
      severity: 'error',
      comment: 'hooks 不得反向依赖 pages/components',
      from: { path: '^src/hooks' },
      to: { path: '^src/(pages|components)' },
    },
    {
      name: 'stores-no-ui',
      severity: 'error',
      comment: 'stores 不得依赖 pages/components/hooks',
      from: { path: '^src/stores' },
      to: { path: '^src/(pages|components|hooks)' },
    },
    {
      name: 'services-only-types-utils',
      severity: 'error',
      comment: 'services（后端交互层）只准依赖 types/utils',
      from: { path: '^src/services' },
      to: { path: '^src/(pages|components|hooks|stores)' },
    },
    {
      name: 'types-utils-pure',
      severity: 'error',
      comment: 'types/utils 是共享底层，不依赖任何业务层',
      from: { path: '^src/(types|utils)' },
      to: { path: '^src/(pages|components|hooks|stores|services)' },
    },
    {
      name: 'no-orphans',
      severity: 'warn',
      comment: '孤儿模块（没人引用的文件）是死代码信号',
      from: { orphan: true, pathNot: ['\\.d\\.ts$', '^src/main\\.tsx', '^src/App\\.tsx', '^src/router'] },
      to: {},
    },
  ],
  options: {
    tsConfig: { fileName: 'tsconfig.json' },
    doNotFollow: { path: 'node_modules' },
    exclude: { path: '\\.(test|spec)\\.(ts|tsx)$' },
  },
}
