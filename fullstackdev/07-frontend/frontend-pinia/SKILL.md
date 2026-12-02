---
name: frontend-pinia
description: Provides guidance for Pinia state management including stores, state, getters, actions, plugins, and TypeScript support. Use when the user asks about Pinia, needs to manage application state, create stores, implement state persistence, or migrate from Vuex.
license: Apache-2.0
---
## When to use this skill

Use this skill whenever the user wants to:
- Set up Pinia state management in Vue 3 applications
- Create stores with defineStore()
- Work with state, getters, and actions
- Use Pinia with Composition API
- Use Pinia with Options API
- Implement SSR (Server-Side Rendering) with Pinia
- Create and use Pinia plugins
- Access stores in components
- Share state between components
- Persist state with plugins
- Test Pinia stores
- Migrate from Vuex to Pinia

## How to use this skill

This skill is organized to match the Pinia official documentation structure (https://pinia.vuejs.org/introduction.html, https://pinia.vuejs.org/core-concepts/, https://pinia.vuejs.org/api/). When working with Pinia:

1. **Identify the topic** from the user's request (Introduction / Core Concepts / Cookbook / SSR / API).

2. **Look up the topic in the official Pinia documentation** — the authoritative source for APIs and patterns:
   - Introduction/介绍 → https://pinia.vuejs.org/introduction.html
   - Core Concepts/核心概念 (state, getters, actions, plugins) → https://pinia.vuejs.org/core-concepts/
   - Cookbook/食谱 (composables, testing, migrations, HMR) → https://pinia.vuejs.org/cookbook/
   - SSR/服务端渲染 (incl. Nuxt) → https://pinia.vuejs.org/ssr/
   - API Reference/API 参考 (defineStore, createPinia, map helpers, @pinia/testing, @pinia/nuxt) → https://pinia.vuejs.org/api/

3. **Use the local templates** when scaffolding stores:
   - `templates/store-setup.md` — Pinia installation and store wiring (app setup, provide/inject, per-request state)
   - `templates/store-template.md` — ready-to-adapt store definitions (Options API and Setup/Composition API store templates)

4. **Follow the official guidance** and keep outputs consistent with Pinia documentation.

## Best Practices

1. **Use defineStore()**: Always use defineStore() to create stores
2. **Store naming**: Use descriptive store IDs
3. **State structure**: Keep state flat and normalized when possible
4. **Getters**: Use getters for computed values derived from state
5. **Actions**: Use actions for async operations and mutations
6. **TypeScript**: Use TypeScript for type safety
7. **Store composition**: Split large stores into smaller, focused stores
8. **SSR**: Use proper SSR setup for server-side rendering
9. **Plugins**: Use plugins for cross-cutting concerns
10. **Testing**: Write tests for stores and actions

## Resources

- **Official Documentation**: https://pinia.vuejs.org/
- **Introduction**: https://pinia.vuejs.org/introduction.html
- **Core Concepts**: https://pinia.vuejs.org/core-concepts/
- **API Reference**: https://pinia.vuejs.org/api/
- **GitHub Repository**: https://github.com/vuejs/pinia

## Keywords

Pinia, state management, store, Vue 3, Composition API, Options API, defineStore, state, getters, actions, plugins, SSR, server-side rendering, TypeScript, Vuex migration, 状态管理, 存储, 组合式 API, 选项式 API, 插件, 服务端渲染, 类型支持

