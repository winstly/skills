---
name: fsd-delivery-docker
description: Docker 交付全链路——从入门概念（容器 vs VM/架构/Image·Container·Registry/安装/首个容器/CLI 基础）到生产级 docker-compose 编排（多容器/depends_on/profiles/override/kompose 迁移）。当用户问 Docker 是什么/学 Docker/写 Dockerfile 周边/编写或修改 docker-compose.yml/多容器服务编排时使用。触发词：Docker、容器、docker-compose、compose 文件、多容器、服务编排、container。不适用：K8s 编排；CI/CD 流水线设计。
---

# fsd-delivery-docker —— Docker 交付

| 用户想要 | 读 |
|---------|-----|
| 入门：Docker 概念/架构/安装/第一个容器/CLI 基础 | [basics/GUIDE.md](basics/GUIDE.md)（+ [basics/references/](basics/references/) [basics/examples/](basics/examples/)） |
| 进阶：生产级 docker-compose.yml/多容器编排/profiles/override | [compose/GUIDE.md](compose/GUIDE.md)（+ [compose/references/](compose/references/) [compose/examples/](compose/examples/)） |

## 推进规则

- 用户带着具体 compose 问题来 → 直接进 compose 层，不回炉概念
- 概念层的判断标准：说不清 Image/Container/Registry 三者关系 → 先补 basics
- 交付门禁：compose 文件里的命令逐一复跑过才算交付（继承 fsd 根路由 P5 铁律）
