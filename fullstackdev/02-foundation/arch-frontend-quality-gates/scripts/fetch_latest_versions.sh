#!/usr/bin/env bash
# 前端 12 门禁全量包最新版本检索（铁律 1：版本禁止凭记忆——接入/升级前必跑）
# 依赖：npm（或 curl 直连 registry）；失败行会自报 FETCH-FAIL
set -u

PKGS="
eslint @eslint/js typescript typescript-eslint eslint-config-prettier globals
prettier
stylelint stylelint-config-standard postcss-html
dependency-cruiser
vitest @vitest/coverage-v8 jsdom
jest ts-jest @vue/vue3-jest
lint-staged simple-git-hooks
audit-ci
@playwright/test
@stryker-mutator/core @stryker-mutator/vitest-runner
vite webpack webpack-cli
vue vue-tsc eslint-plugin-vue @vitejs/plugin-vue @vue/test-utils pinia
react eslint-plugin-react eslint-plugin-react-hooks @vitejs/plugin-react @testing-library/react
npm
"

echo "# 前端门禁版本快照（$(date +%Y-%m-%d) npm view 实测）"
echo "# 换大版本必读官方迁移指南；配套约束见 references/version-matrix.md"
echo "$PKGS" | tr ' ' '\n' | grep -v '^$' | while read -r p; do
  v=$(npm view "$p" version 2>/dev/null) && echo "$p: $v" || echo "$p: FETCH-FAIL（检查网络/registry 后重跑）"
done

echo ""
echo "# 配套核对（peerDependencies 声明的支持范围）："
echo "#   npm view typescript-eslint peerDependencies"
echo "#   npm view eslint-plugin-vue peerDependencies"
echo "#   npm view vue-tsc peerDependencies"
