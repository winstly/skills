---
name: fsd-dev-persistence
description: Java 持久化全家桶——MySQL（SQL 语法/函数/索引/优化/复制/备份/高可用）、MyBatis（XML vs 注解/ResultMap 复用/association·collection 关联查询/N+1 决策/动态 SQL/#与$防注入/分页）、MyBatis-Plus（LambdaQueryWrapper/分页插件/乐观锁@Version/逻辑删除@TableLogic/自动填充/防全表更新）。当用户写 SQL/建表/调索引/写 Mapper/配分页/用 MyBatis-Plus CRUD 时使用。触发词：MySQL、SQL、索引、慢查询、MyBatis、Mapper、MyBatis-Plus、分页、逻辑删除、N+1。不适用：Redis 缓存（用 fsd-dev-redis）。
---

# fsd-dev-persistence —— 持久化三层

自底向上三层，按问题所在层取读：

| 层 | 用户想要 | 读 |
|----|---------|-----|
| MySQL | SQL 语法/函数/索引设计/慢查询优化/复制备份高可用 | [mysql/GUIDE.md](mysql/GUIDE.md) |
| MyBatis | XML vs 注解、ResultMap、关联查询与 N+1、动态 SQL、SQL 注入防护 | [mybatis/GUIDE.md](mybatis/GUIDE.md)（+ [mybatis/references/](mybatis/references/) [mybatis/examples/](mybatis/examples/)） |
| MyBatis-Plus | LambdaQueryWrapper、分页/乐观锁/逻辑删除/自动填充插件、ActiveRecord vs Mapper | [mybatis-plus/GUIDE.md](mybatis-plus/GUIDE.md)（+ [mybatis-plus/references/](mybatis-plus/references/) [mybatis-plus/examples/](mybatis-plus/examples/)） |

## 分层裁决

- **写法问题先看上层**：用了 MyBatis-Plus 的项目，优先 LambdaQueryWrapper 而不是手写 XML；MP 解决不了才下沉到 MyBatis XML
- **性能问题先看下层**：慢查询的根因通常在 MySQL 索引层，不在 Mapper 写法层——先 `EXPLAIN` 再改代码
- mybatis 与 mybatis-plus 互补：mybatis 侧重 XML/ResultMap/SQL 写法，mybatis-plus 侧重增强功能
