# Lesson 3: Skills as Workflow

> **Pillar 3:** *"Skills are the new commands — your SDLC encoded for agents: multi-step workflows the agent auto-detects and invokes."*

## Overview

In this lesson you will create a **project TDD skill** at `.cursor/skills/tdd/SKILL.md` — the same path your **`tdd-skill.mdc`** rule from Lesson 2 already references. Once this file exists, the agent can load a full red-green-refactor workflow instead of only emitting a WARNING. You will then build the **PetService** business logic layer using TDD.

**Framing:** Anything you would once have saved as a short **slash-triggered prompt** belongs in the repo as a **skill** (or triggered by a **rule**) when it encodes a real workflow. Skills are versioned, reviewable, and composable with rules — they are the durable replacement for one-off command text.

In Lesson 1 you may have installed a **community** `tdd` skill under `.agents/skills/` via `npx skills add`. This lesson’s file is **repo-local** under `.cursor/skills/tdd/` so the rule has a stable, reviewable contract for *this* codebase.

By the end of this lesson you will have:
- `.cursor/skills/tdd/SKILL.md` authored from **plan-first prompts** in [assets/PROMPT.md](assets/PROMPT.md) so Lesson 2’s rule loads real behavior
- `PetService` with CRUD and search, built via **Lesson 3 — PetService** RED/GREEN blocks in the same asset file (no implementation pasted in this lesson)
- A clear distinction: **rules** decide *when* standards apply; **skills** encode longer *how* workflows the model should read end-to-end

**Prerequisite:** Lessons 1–2 complete (Pet model + PetStore with passing tests).

## Session setup (required)

Work from the same project root as earlier lessons:

```bash
cd tdd-dayone
```

## Week-one alignment

**Rules as repeatable work** — Cursor rules are checklists the agent applies every session so teammates do not rely on memory for tribal workflow steps. Keep the **same structure** across project rules (template: Lesson 2, Exercise 1): Purpose → When this applies → Must / Must not → Verification → optional Skill gate.

**Skill gate (convention for rules)** — When everyday triggers match (implement, refactor, fix), a rule may require: read and follow `<path>/SKILL.md`. If that file is **missing**, emit an explicit **WARNING**, **do not block** the task, and **do not pretend** the skill ran.

**Team rules example (Qodo)** — Canonical Qodo fetch behavior for this course lives at [rules/qodo-rules-get.mdc](../rules/qodo-rules-get.mdc) (copy into `.cursor/rules/qodo-rules-get.mdc` in your project if you have not already).

---

## Exercise 1: Create a TDD workflow skill

**Skills** are multi-step workflows the agent **auto-detects and invokes** when context matches (for example, edits under `src/` or `tests/` with your **`tdd-skill.mdc`** rule). They replace the old pattern of pasting the same instructions — or maintaining parallel **saved chat prompts** — every session.

### Step 1 — Create the skills directory

```bash
mkdir -p .cursor/skills/tdd
```

### Step 2 — Plan the skill (then Agent writes `SKILL.md`)

Do **not** paste a full skill body from this lesson. Lock structure and intent in **Plan mode**, then let **Agent mode** create `.cursor/skills/tdd/SKILL.md` from [assets/PROMPT.md](assets/PROMPT.md).

#### This is the way: plan → review → repeat (then Agent)

```mermaid
flowchart TD
  Plan[Plan]
  Review[Review]
  Complete{Complete?}
  Build[Agent write SKILL.md]

  Plan --> Review
  Review --> Complete
  Complete -->|No: refine| Plan
  Complete -->|Yes| Build
```

1. In **Plan** mode (`/plan`, model **Auto**), use **Lesson 3 — TDD skill (Plan mode only)** in [assets/PROMPT.md](assets/PROMPT.md). Refine until the spec names frontmatter fields, section titles, RED → GREEN → REFACTOR → VERIFY behavior, and stop conditions.
2. **Review** against the checklist below.
3. **Refine** — plan → review → repeat until the checklist passes.

#### Exercise 1 acceptance checklist (must pass before Agent)

- **YAML** requirements: `name: tdd` and a one-line **description** matching test-first work for `src/` and `tests/`.
- **When to invoke** matches what **`tdd-skill.mdc`** already triggers on.
- **Workflow** mandates strict ordering (RED → GREEN → REFACTOR → VERIFY) with actionable bullets, not vague “write tests” language.
- **Stop conditions** are explicit (tests green, no rule violations, no extra behavior).
- **Out of scope:** skill stays generic — no PetService domain baked into the skill file.

#### Agent mode — create the skill file

Switch to **Agent** mode. Paste the approved plan if needed, then use **Lesson 3 — TDD skill (Agent — create SKILL.md)** from [assets/PROMPT.md](assets/PROMPT.md).

Confirm `.cursor/skills/tdd/SKILL.md` exists and reads coherently as the handoff your rule will load.

### Why a skill (and a rule that points at it)?

**Rules** (like `tdd-skill.mdc`) load every session and define *when* to run test-first work. **Skills** hold the long procedure the model should *read and execute*. Together they replace “remember to TDD” — and replace **reusable prompt text** that used to live only in chat or ad-hoc snippets — with **automation-friendly text in the repo**.

### Plan refresh checkpoint

Before implementing `PetService`, use Plan Mode or `/plan` and update `PLAN.md` per **`living-plan.mdc`** (dated section or delta + link if the plan is large). The plan should:

- State that `.cursor/skills/tdd/SKILL.md` now exists and backs **`tdd-skill.mdc`**.
- Include acceptance criteria for service-layer validation, persistence, and search behavior.
- LLM output is non-deterministic, so do not expect an exact matching response; use [assets/PROMPT.md](assets/PROMPT.md) **Lesson 3 — PetService** sections and the exercise checklist as the source of truth for RED/GREEN handoffs.

---

## Exercise 2: RED — PetService (plan → review → repeat)

The **`PetService`** uses **`PetStore`** for persistence and **`validatePetInput`** / **`createPet`** from Lesson 1. Requirements and tests are specified through **Lesson 3 — PetService RED (Plan mode only)** in [assets/PROMPT.md](assets/PROMPT.md), not as TypeScript in this lesson.

### This is the way: plan → review → repeat (then Agent RED)

```mermaid
flowchart TD
  Plan[Plan]
  Review[Review]
  Complete{Complete?}
  Build[Agent RED build]

  Plan --> Review
  Review --> Complete
  Complete -->|No: refine| Plan
  Complete -->|Yes| Build
```

1. In **Plan** mode, use **Lesson 3 — PetService RED (Plan mode only)** in [assets/PROMPT.md](assets/PROMPT.md). Refine **business requirements** (including verbatim **`Pet not found`** where relevant), **TDD — RED only**, and **test outline** until they form one handoff.
2. **Review** against the checklist below, focusing on requirement coverage instead of matching any exact model wording.
3. **Refine** until the checklist passes.

### Exercise 2 acceptance checklist (must pass before Agent mode)

- **Business requirements** cover `addPet`, `findPet`, `updatePet` (including not-found string), `removePet`, `searchPets` (filters, combinations, seeded five-pet dataset), and `listPets`.
- **Types** in the plan: result shape (`success`, optional `pet`, optional `errors`) and search query shape.
- **RED only:** next Agent step adds **`tests/services/pet-service.test.ts`** and **`src/services/pet-service.ts`** scaffolding so **`npm test` runs** with **every PetService test failing**; Lessons **1–2** suites stay green.
- **Test outline** lists `describe` / `it` **intents** and import symbols by name.

### Agent mode — RED build (tests + scaffolding)

Switch to **Agent** mode. Use **Lesson 3 — PetService RED (Agent — tests + scaffolding)** from [assets/PROMPT.md](assets/PROMPT.md).

### Verify RED

```bash
npm test
```

PetService tests should **fail**; Pet and PetStore tests should still **pass**.

---

## Exercise 3: GREEN + REFACTOR — Implement PetService

Follow **`.cursor/skills/tdd/SKILL.md`** for sequencing. You already completed RED; now GREEN.

- **`no-server.mdc`**, **`testing.mdc`**, **`tdd-skill.mdc`** (skill now exists), **`qodo-rules-get.mdc`** if applicable — same rule stack as Lesson 2.

### Agent mode — GREEN

Use **Lesson 3 — PetService GREEN (Agent — satisfy tests)** from [assets/PROMPT.md](assets/PROMPT.md) only after PetService RED is honest (**zero passing** PetService tests).

Refactor in small steps; keep tests green.

### Verify GREEN

```bash
npm test
```

All tests across all three layers should pass.

---

## Recap

| What you built | Type | Why |
|---------------|------|-----|
| `.cursor/skills/tdd/SKILL.md` | Skill | Full TDD workflow from PROMPT plan + Agent; **`tdd-skill.mdc`** loads it |
| `src/services/pet-service.ts` | Source | Business logic: CRUD + search |
| `tests/services/pet-service.test.ts` | Test | Coverage driven by PROMPT RED spec |

### Key takeaway

> **Rules** say *when* standards apply (including “read this skill”). **Skills** say *how* to execute a long workflow — they are the **new commands**: repeatable, repo-local, and composable with rules, so you stop re-typing the same SDLC instructions every chat.

---

## What's Next

In **Lesson 4**, you will add **hooks** — deterministic scripts that the agent cannot bypass — and build the final UI service layer. Hooks are the architect reviewer's strongest tool: rules suggest, but hooks enforce.
