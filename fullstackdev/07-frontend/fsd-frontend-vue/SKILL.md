---
name: fsd-frontend-vue
description: Vue 3 全家桶——Vue 3 核心（组件/响应式/组合式 API/生命周期/TypeScript/官方指南与 API 参考）、Vue Router v4（路由配置/嵌套路由/导航守卫）、Pinia（store/state/getters/actions/插件/持久化/Vuex 迁移）。当用户开发 Vue 3 应用、写组件、配路由、管状态时使用。触发词：Vue、Vue3、组件、组合式 API、composables、Vue Router、路由、导航守卫、Pinia、store、状态管理、Vuex 迁移。不适用：React（前端工程门禁可用 fsd-arch-frontend-gates）；纯 UI 视觉设计。
---

# fsd-frontend-vue —— Vue 3 全家桶

三个子库，几乎总是一起出现；按问题域取读：

| 域 | 用户想要 | 读 |
|----|---------|-----|
| Vue 3 核心 | 组件/响应式/reactivity/生命周期/built-ins/TS 支持 | [vue3/GUIDE.md](vue3/GUIDE.md)（+ [vue3/api/](vue3/api/) [vue3/examples/](vue3/examples/) [vue3/templates/](vue3/templates/)） |
| 路由 | 路由配置/嵌套/导航守卫/编程式导航 | [vue-router/GUIDE.md](vue-router/GUIDE.md)（+ [vue-router/api/](vue-router/api/) [vue-router/examples/](vue-router/examples/)） |
| 状态 | store 定义/getters/actions/插件/持久化/Vuex 迁移 | [pinia/GUIDE.md](pinia/GUIDE.md)（+ [pinia/templates/](pinia/templates/)） |

## 口径

- 新项目默认组合式 API + `<script setup>` + Pinia；Options API 只在维护存量时沿用
- 状态归属裁决：组件内状态用 ref/reactive，跨组件共享才进 Pinia store——别把什么都塞 store
- 工程级问题（ESLint/门禁/构建约束）不在本 skill，走 fsd-arch-frontend-gates
