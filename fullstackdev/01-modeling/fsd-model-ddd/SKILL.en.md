---
name: fsd-model-ddd
description: Six-step DDD domain modeling pipeline — scope → subdomains → event storming → aggregates → bounded contexts → context map. Use when the user wants domain modeling, DDD boundary design, aggregate design, event storming, bounded contexts, or context mapping, or wants to turn a vague requirement into a codable domain model. Not for pure coding with a settled model (use dev-* skills) or layering/architecture questions (use fsd-arch-hexagonal).
---

> 中文版：[SKILL.md](SKILL.md)

Six steps form one pipeline and six independently enterable chapters. **Locate the step matching the user's intent, read the matching reference file and follow it; for the full flow, proceed in order — each step's output feeds the next.**

| # | The user wants to | Read | Output |
|---|-------------------|------|--------|
| 1 | converge a vague requirement into modeling input | [references/en/01-scope.md](references/en/01-scope.md) | problem statement / goals·non-goals / constraints / glossary seeds / risks |
| 2 | inventory capabilities, classify subdomains (Core/Supporting/Generic) | [references/en/02-subdomains.md](references/en/02-subdomains.md) | subdomain inventory + core domain declaration + ownership |
| 3 | run event storming / domain storytelling | [references/en/03-discover.md](references/en/03-discover.md) | event flow + command/event candidates + hotspots |
| 4 | design aggregate boundaries (roots/entities/VOs/transactions) | [references/en/04-aggregates.md](references/en/04-aggregates.md) | aggregate design + invariants + consistency strategy |
| 5 | draw bounded contexts and a ubiquitous language | [references/en/05-contexts.md](references/en/05-contexts.md) | context boundaries + glossary + ownership + ADRs |
| 6 | map relationships and integration between contexts | [references/en/06-context-map.md](references/en/06-context-map.md) | context map + patterns + contract ownership + versioning |

Rules: enter at any step when the user brings prior outputs; steps 4 and 5 may run in parallel and backtrack into each other; each output must be persisted (CLAUDE.md / design doc) for downstream fsd-arch-java-gates and fsd-arch-hexagonal; step 1 requires explicit user confirmation before step 2; unstated invariants mean step 4 is not done; a cyclic context map means step 6 is not done.
