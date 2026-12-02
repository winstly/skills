// Stylelint 16+ 已移除内置 stylistic（格式）规则——格式归 Prettier，本配置只管逻辑规则
// （重复选择器/未知属性/无效 hex 等）。探针：同一文件写两个相同选择器 → no-duplicate-selectors
module.exports = {
  extends: ['stylelint-config-standard'],
  overrides: [
    {
      // 缺此 override，.vue 的 <style> 块静默漏扫（假门禁清单 #7）
      files: ['**/*.vue'],
      customSyntax: 'postcss-html',
    },
  ],
  ignoreFiles: ['dist/**', 'coverage/**', 'node_modules/**'],
}
