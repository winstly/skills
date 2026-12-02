# skills

Claude Code（及兼容 Agent Skills 规范的编码代理）技能库。

## 目录

| 目录 | 说明 |
|------|------|
| [fullstackdev/](fullstackdev/README.md) | Java 全栈（DDD 架构）skill 集，37 个 skill，按研发时序分 8 个阶段 |

## fullstackdev 速览

按"什么时候用它"（研发时序）分 8 个阶段，入口是 `00-pipeline/pipeline-dev-lifecycle` 编排器：

```
01 建模 → 02 奠基 → 03 编码 → 04 测试 → 05 审查 → 06 交付
07 前端 与 08 工具 横向支撑全链路
```

阶段地图、命名规则、主链路与口径权威详见 [fullstackdev/README.md](fullstackdev/README.md)。

## 使用方式

每个 skill 是一个含 `SKILL.md`（frontmatter 声明 `name`/`description`）的目录，按需附带 `references/`、`examples/`、`assets/`、`scripts/`、`evals/` 等支撑材料。把需要的 skill 目录复制（或软链）到项目的 `.claude/skills/`（或全局 `~/.claude/skills/`）即可被 Claude Code 自动发现与触发。

部分 skill 提供双语版本：`SKILL.md` 为中文，`SKILL.en.md` 为英文。
