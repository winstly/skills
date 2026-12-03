---
name: fsd-dev-conventions
description: Java 编码规范与开发手册合集——统一日志(SLF4J+Lombok)/Bean 注解选择/判空口径(Objects/Optional)/工具类优先级(Spring→Commons→Hutool→Guava)/注释规范，以及阿里巴巴 Java 开发手册（嵩山版）七大维度规约（编程/异常日志/单元测试/安全/MySQL/工程结构/设计）。当需要"按 Java 规范重构/Review/补全注释/统一日志/查阿里规约/命名规范/代码规范检查"时使用。触发词：Java规范、阿里规约、开发手册、编程规约、代码风格、注释规范。不适用：机器可卡的门禁配置（用 fsd-arch-java-gates）；具体库用法（用对应 fsd-dev-* skill）。
---

# fsd-dev-conventions —— Java 编码规范合集

两份规范，按需取用：

| 用户想要 | 读 |
|---------|-----|
| 项目级编码与注释约定：日志/Bean 注解/判空/工具类优先级/分层注释一致性 | [conventions/GUIDE.md](conventions/GUIDE.md)（+ [conventions/references/](conventions/references/)） |
| 阿里开发手册规约：编程/异常日志/单测/安全/MySQL/工程结构/设计七维度 | [manual/GUIDE.md](manual/GUIDE.md)（+ [manual/references/](manual/references/)） |

## 口径裁决

- 两份规范冲突时：**机器规则优先**——以 fsd-arch-java-gates 的 checkstyle/PMD/ArchUnit/import-control 实际配置为准（它是可执行口径，本 skill 是知识与方法论层）
- 已知对齐点：判空口径（Objects/Optional）以 gates 的 commons-lang3 优先规约为准
- 规范要能机器化的尽量机器化：审查时发现的重复违规，建议沉淀为 gates 规则而不是靠人肉盯
