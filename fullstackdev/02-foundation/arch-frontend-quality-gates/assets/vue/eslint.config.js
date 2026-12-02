// ESLint flat config —— Vue 线（ESLint 9+ 唯一配置形态，.eslintrc 已废）
// 职责切分：ESLint 管逻辑，Prettier 管格式——eslint-config-prettier 永远放最后（假门禁清单 #6）
// 实证命令：eslint --print-config src/App.vue（打出最终生效规则集才算配置生效，铁律 3）
import js from '@eslint/js'
import globals from 'globals'
import tseslint from 'typescript-eslint'
import pluginVue from 'eslint-plugin-vue'
import prettier from 'eslint-config-prettier'

export default tseslint.config(
  {
    // 缺 ignores 会扫产物目录；glob 必须覆盖 .vue（假门禁清单 #4）
    ignores: ['dist/**', 'coverage/**', 'node_modules/**', 'playwright-report/**'],
  },
  js.configs.recommended,
  ...tseslint.configs.recommended,
  ...pluginVue.configs['flat/recommended'],
  {
    files: ['**/*.vue'],
    languageOptions: {
      // SFC 的 <script lang="ts"> 用 ts parser 解析
      parserOptions: { parser: tseslint.parser },
    },
  },
  {
    languageOptions: {
      globals: { ...globals.browser },
    },
    rules: {
      'no-debugger': 'error',
      'no-console': ['warn', { allow: ['warn', 'error'] }],
      // any 是类型系统的逃生舱——显式声明 error，不依赖 recommended 的默认等级
      '@typescript-eslint/no-explicit-any': 'error',
      // 分层依赖方向由 dependency-cruiser 权威裁决（对标 ArchUnit），此处不管 import 方向
    },
  },
  prettier,
)
