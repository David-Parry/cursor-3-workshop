# AI-Native Engineering Training Program

This repository is a hands-on, Cursor-native curriculum for teams moving from ad-hoc AI chat to **governed AI-assisted development**. It teaches a four-pillar workflow in sequence: plan-first execution, repository rules, reusable skills, and enforceable hooks, while learners build a layered **Petstore** (TypeScript, Vitest, TDD). The Week 1 material emphasizes the shift from developer to **architect reviewer** with explicit verification and durable artifacts such as `PLAN.md`.

The broader program may extend to MCP, vision/voice agents, and production-scale patterns; **what lives in this repo today** is the Week 1 hands-on curriculum below plus the linked week overview and supporting ADR context.

## Start here

### Hands-on track (do these in order)

Each lesson maps to one pillar. Work through them sequentially; later lessons assume the code and artifacts from earlier ones.

1. [Lesson 1: Plan-first](lessons/lesson-1-plan-first.md) — *No code until there is a testable statement of done and a short plan.* Outcomes: `PLAN.md`, TypeScript + Vitest scaffold, `Pet` model via TDD.
2. [Lesson 2: Rules as architecture](lessons/lesson-2-rules-as-architecture.md) — *Standards are not re-negotiated every chat.* Outcomes: Cursor rules pack (including `qodo-rules-get` from [rules/qodo-rules-get.mdc](rules/qodo-rules-get.mdc)), `PetStore` (localStorage) with TDD via [lessons/assets/PROMPT.md](lessons/assets/PROMPT.md) Lesson 2 blocks, rules composed with skills.
3. [Lesson 3: Skills as workflow](lessons/lesson-3-skills-as-workflow.md) — *Skills are the new commands — multi-step workflows the agent auto-detects and invokes.* Outcomes: repo-local `.cursor/skills/tdd/SKILL.md` and `PetService` using [lessons/assets/PROMPT.md](lessons/assets/PROMPT.md) plan and Agent blocks.
4. [Lesson 4: Hooks as guardrails](lessons/lesson-4-hooks-as-guardrails.md) — *Rules suggest, hooks enforce.* Outcomes: `.cursor/hooks.json`, `PetUIService` via TDD, and a full stack end-state in the learner exercise project's `complete` branch.

### Week overview and teaching notes

[Week one lesson: Developer → Architect Reviewer](week-one-lesson.md) is the **Week 1 hub**: how the `lessons/` track fits the week, the four-pillar mental model, role progression (developer → architect reviewer), a **four-day syllabus** (broader topics than the Petstore exercises alone), and pointers to shared assets.

## Prerequisites

- **Node.js** 18 or newer  
- **Git** and a terminal  
- **Cursor** (recommended) for Plan Mode, rules, skills, and hooks as written in the lessons  

Install commands and project setup begin in [Lesson 1](lessons/lesson-1-plan-first.md).

If you are running the week curriculum, validate local tooling first:
- macOS/Linux: `bash scripts/check-dev-environment.sh`
- Windows PowerShell: `.\scripts\Check-DevEnvironment.ps1`

## Repository map

| Path | Purpose |
|------|---------|
| [lessons/](lessons/) | Step-by-step lesson markdown (main learner path) |
| [lessons/assets/](lessons/assets/) | Shared prompts and reference artifacts for plans |
| [rules/](rules/) | Reusable rule files referenced by lessons (for example Qodo rule guidance) |
| [scripts/](scripts/) | Environment validation scripts for participant setup |
| [docs/adr/](docs/adr/) | Architecture decision records |

Notable assets: [lessons/assets/PROMPT.md](lessons/assets/PROMPT.md) (copy/paste blocks under **Lesson 1 —** through **Lesson 4 —** headings for `/plan` and Agent handoffs). The **lessons folder contract** (pillar → file → `PLAN.md` artifacts) lives in [week-one-lesson.md](week-one-lesson.md), and plan drafts should be evaluated by section completeness and checklist alignment rather than trying to match any exact model phrasing.

## Program weeks

### Week 1: Foundations (but not basic)

**Theme:** AI-native engineering workflows and deterministic agents. The **hands-on execution path** is the pillar track in `lessons/`; broader week topics (including MCP architecture) are documented in [week-one-lesson.md](week-one-lesson.md).

See [week-one-lesson.md](week-one-lesson.md) for the full week narrative and syllabus.

### Week 2: Real-world AI (where it gets interesting)

**Theme (planned):** Vision (documents), voice (customer interaction), and more probabilistic agents.

There are **no Week 2 lesson files in this repository yet**. Treat this section as roadmap language, not a second track you can run from the repo today.

## Architecture decisions

- [ADR-0001 — Record architecture decisions](docs/adr/0001-record-architecture-decisions.md)
- [ADR-0002 — Runtime for autonomous agent execution](docs/adr/0002-runtime-for-autonomous-agent-execution.md)
