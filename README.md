# skills

Claude Code（及兼容 Agent Skills 规范的编码代理）技能库。

## 目录

| 目录 | 说明 |
|------|------|
| [fullstackdev/](fullstackdev/README.md) | Java 全栈（DDD 架构）skill 集，25 个 skill，统一 `fsd-` 前缀，按研发时序分 8 个阶段 |

## fullstackdev 速览

三层调用范式（参考 OpenSpec）：仓库按阶段分目录存真身 → `install.sh` 平铺软链到 `~/.agents/skills/`（跨 harness）→ `~/.claude/skills/` 二次软链 → 根 skill `fsd` 意图分发表路由 → 单点 skill 首尾交接串链。

```
P0 需求接入 → P1 建模 → P2 奠基 → P3 研发 → P4 审查 → P5 交付
（07 前端 与 08 工具 横向支撑全链路）
```

安装：

```bash
cd fullstackdev && ./install.sh
```

阶段地图、命名规则、合并判据与口径权威详见 [fullstackdev/README.md](fullstackdev/README.md)。

## skill 结构约定

每个 skill 是一个含 `SKILL.md`（frontmatter 声明 `name`/`description`）的目录，按需附带 `references/`、`examples/`、`assets/`、`scripts/`、`evals/` 等支撑材料。合并型 skill 的子章节在 `references/*.md` 或子目录 `GUIDE.md`（渐进披露，按需加载）。

部分 skill 提供双语版本：`SKILL.md` 为中文，`SKILL.en.md` 为英文。
