// ESLint flat config —— React 线（ESLint 9+ 唯一配置形态）
// eslint-plugin-react 的 flat 写法是 configs.flat.*——老写法在 flat 下不生效（漂移警示见 version-matrix）
// 实证命令：eslint --print-config src/App.tsx
import js from '@eslint/js'
import globals from 'globals'
import tseslint from 'typescript-eslint'
import react from 'eslint-plugin-react'
import reactHooks from 'eslint-plugin-react-hooks'
import prettier from 'eslint-config-prettier'

export default tseslint.config(
  {
    ignores: ['dist/**', 'coverage/**', 'node_modules/**', 'playwright-report/**'],
  },
  js.configs.recommended,
  ...tseslint.configs.recommended,
  {
    files: ['**/*.{ts,tsx,js,jsx}'],
    ...react.configs.flat.recommended,
    settings: { react: { version: 'detect' } },
  },
  {
    files: ['**/*.{ts,tsx,js,jsx}'],
    ...reactHooks.configs.flat.recommended,
  },
  {
    languageOptions: {
      globals: { ...globals.browser },
    },
    rules: {
      'no-debugger': 'error',
      'no-console': ['warn', { allow: ['warn', 'error'] }],
      '@typescript-eslint/no-explicit-any': 'error',
      // React 17+ JSX transform 不需要 import React
      'react/react-in-jsx-scope': 'off',
      // hooks 依赖数组是 React 侧高频真实缺陷源，保持 error
      'react-hooks/exhaustive-deps': 'error',
    },
  },
  prettier,
)
