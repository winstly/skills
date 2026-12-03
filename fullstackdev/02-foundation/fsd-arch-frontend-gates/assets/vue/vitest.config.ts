// Vitest 配置 —— Vue 线。thresholds = 覆盖率门禁（jacoco 对标）；
// 迁移模式：先实测基线再从基线起步，收紧计划写进交付说明
import { defineConfig } from 'vitest/config'
import vue from '@vitejs/plugin-vue'

export default defineConfig({
  plugins: [vue()],
  resolve: {
    alias: { '@': new URL('./src', import.meta.url).pathname },
  },
  test: {
    environment: 'jsdom',
    include: ['src/**/*.{test,spec}.ts'],
    coverage: {
      provider: 'v8', // 与 @vitest/coverage-v8 同主版本（配套约束见 version-matrix）
      reporter: ['text', 'html'],
      exclude: ['src/types/**', 'src/main.ts', 'src/router/**', 'src/**/*.d.ts'],
      thresholds: { lines: 70, functions: 70, branches: 60, statements: 70 },
    },
  },
})
