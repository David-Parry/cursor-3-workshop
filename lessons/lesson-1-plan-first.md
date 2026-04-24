# Lesson 1: Plan-First

> **Pillar 1:** *"No code until there is a testable statement of done and a short plan."*

## Overview

In this lesson you will learn the **plan-first** discipline: research the problem, write a plan with acceptance criteria, **review and refine the plan in a loop**, and only then write code. The habit is **plan → review → repeat** until the plan is complete enough to implement. You will apply this through **Test-Driven Development (TDD)** — the ultimate plan-first practice, because you write the test (the plan) before the implementation.

By the end of this lesson you will have:
- A written plan for the Petstore domain model
- A fully scaffolded TypeScript + Vitest project
- A `Pet` model built entirely with TDD (red → green → refactor)

---

## Prerequisites

- Node.js 18+ installed
- A code editor (Cursor IDE recommended)
- Terminal access
- Git

---

## Exercise 0: Install Community Skills

Before we plan or write any code, let's give our AI agent **context about TypeScript projects and TDD workflow**. Cursor has a growing ecosystem of community skills — reusable workflow definitions you can pull into any project. We'll install two now so the agent understands both TypeScript structure and test-first implementation flow.

> In **Lesson 3** we will author `.cursor/skills/tdd/SKILL.md` from scratch. For now, we pull a community TDD skill off the shelf to see how skills work in practice.

### Step 1 — Browse available skills

The open skills registry at [skills.sh](https://skills.sh) catalogs 215+ skills for AI coding agents. You can search from the terminal:

```bash
npx skills find typescript
```

### Step 2 — Install TypeScript and TDD skills

We'll use **`typescript-advanced-types`** from `wshobson/agents` — a public community skill that teaches the agent TypeScript conventions, type-system patterns, and maintainable project structure.

We'll also use **`tdd`** from `mattpocock/skills` — a public skill focused on red-green-refactor, behavior-first testing, and incremental test-driven delivery.

Before you create the project files, create a working lesson directory and install skills there.

**Using the skills CLI (works for Cursor, Claude Code, and other agents):**

```bash
mkdir -p tdd-dayone
cd tdd-dayone
npx skills add wshobson/agents@typescript-advanced-types -y
npx skills add mattpocock/skills@tdd -y
```

Flag -y installs Project-scope create a `skills-lock.json` file in the project root.

Treat skills like dependencies:
- Commit `skills-lock.json` to lock skill versions for the team
- Install skills locally for each project
- Do not commit `.agents/` installed skill artifacts

This keeps the project reproducible while avoiding non-project-authored content in the repository.

**From this point onward, all commands in this lesson assume your terminal is in the Project `tdd-dayone`.**

Launch Cursor from this folder so it opens as the active project:

```bash
cursor .
```

If this shows "No Cursor IDE installation found", your `cursor` command is configured for agent mode only. In that case use one of these:

```bash
# macOS app launcher fallback
open -a "Cursor" "$(pwd)"
```

```powershell
# Windows app launcher fallback (PowerShell)
Start-Process "cursor" -ArgumentList "."
```

Or open Cursor manually and choose **File -> Open Folder...** then select `tdd-dayone`.

### Step 3 — Verify the skill is loaded

Open Cursor and start a new chat. The agent should now have TypeScript and TDD context in scope. You can confirm by asking:

> "What skills do you have loaded for this project?"

### Why install a skill before planning?

Skills shape how the agent *thinks about* your project. By loading both a TypeScript skill and a TDD skill before writing the plan, the agent's suggestions follow strict typing conventions and a test-first workflow. This is the same principle as rules (Lesson 2), but skills encode reusable *workflows*.

> **Preview:** In Lesson 3, you will author `.cursor/skills/tdd/SKILL.md` — a repo-local TDD skill your Lesson 2 **`tdd-skill.mdc`** rule already points at (until then, the rule warns and continues). Community skills under `.agents/skills/` give you a baseline; that file encodes *your* team's process for this codebase.

---

## Exercise 1: Write the Plan

Before touching any code, write a plan. We'll use a prompt that leverages both skills from Exercise 0 so the plan is TypeScript-strong and test-first.

### This is the way: plan → review → repeat

Treat planning as a **loop**, not a one-shot prompt. You generate a draft, **review** it against what "good" looks like, then either accept it or **send the agent back to revise the plan** (still in Plan mode) until you are ready to implement. Break out of the loop when the plan is **complete**: clear layout, acceptance criteria you could test against, and no obvious gaps.

```mermaid
flowchart TD
  Plan[Plan]
  Review[Review]
  Complete{Complete?}
  Build[Build]

  Plan --> Review
  Review --> Complete
  Complete -->|No: refine| Plan
  Complete -->|Yes| Build
```

**In practice:** after each revision, read the plan again (or ask the agent to summarize changes). If something is missing — for example **where source files vs test files live** — stay in Plan mode and ask for an update rather than starting to code.

### Step 1 — Prompt the agent to generate the plan

Open Cursor and run `/plan` with model selection set to **Auto**. Use the prompt from:

- [`assets/PROMPT.md`](assets/PROMPT.md) — **Lesson 1 — Phase 1 plan (copy/paste)** (tooling + hello-world; avoids baking the full domain into the first plan)

The agent — informed by the TypeScript and TDD skills — should produce a plan that follows TypeScript conventions (strict types, proper module structure, `as const` patterns) and test-first execution. **Do not treat the first output as final**; you will review it in Step 2.

### Step 2 — Review the plan

**This is the way:** your first pass is *draft → review*. Read the generated plan like a design doc: goal, tooling, layout, domain model, acceptance criteria, risks, rollback.

LLM output is non-deterministic, so do not expect an exact matching draft; review for TypeScript-specific choices, explicit test-first criteria, and a clear **project layout** (how code is organized before you create folders). A Phase 1 plan from [`assets/PROMPT.md`](assets/PROMPT.md) will intentionally omit full domain and petstore sections until you extend the plan in Plan mode.

The reference is organized into sections (goal, tooling, domain model, architecture, acceptance criteria, risks, rollback, execution order). Use it as a checklist: if your plan skips a section or stays vague, that is a signal to **repeat** the loop — go back to Plan mode with a targeted prompt (Step 3).

**Checkpoint:** Could a teammate red-team the acceptance criteria in five minutes? If anything is fuzzy, you are not done reviewing.

### Step 3 — Refine the plan (still in Plan mode), then review again

One refinement worth **always** calling out explicitly: **source files and test files in separate folders** (for example `src/` for application code and `tests/` for Vitest files — not colocated beside implementation). **stay in Plan mode** and prompt the agent to update the plan, for example:

> Update the plan: we want **source files and test files in separate top-level folders** (e.g. `src/` and `tests/`). Specify Vitest discovery (`test.include` or equivalent), naming for test files, and how tests import from `src/` (relative paths or path aliases).

Then **review the new plan** the same way as Step 2. If something still feels incomplete, prompt again — **plan → review → repeat** until you are satisfied, then exit Plan mode and move to Exercise 2.

### Why this matters

A plan forces you to **think before you type**. In an AI-native workflow, the plan is the artifact you hand to the agent (or a teammate) so they know *what* to build and *when they are done*. Without a plan — and without a **review loop** — you get scope creep, rework, and "works on my machine" surprises.

**Checkpoint:** Show your **final** plan to a partner after the loop. Can they still break it in five minutes? If yes, run one more refinement.

---

## Exercise 2: Set Up the TDD Project

### This exercise vs “build the entire plan”

**Exercise 2** means **you** verify the toolchain: `npm install`, a short-lived **smoke test** under `tests/`, `npm test`, then delete the smoke file. It does **not** mean “approve `PLAN.md` at the repo root and ask the agent to implement every implementation todo in one go.”

For this step, use [`assets/PROMPT.md`](assets/PROMPT.md) as the prompt source and ask the agent to run a **small, bounded workload**: toolchain setup + smoke verification only. The agent should explain what it changed and why, and you should review the result before approving the next run.

If an agent already scaffolded the project and `npm test` passes, you can treat the smoke test below as **optional**; the goal is to confirm Vitest and jsdom (`localStorage`) work before RED.

All commands below assume you are still in `tdd-dayone`.

### Mini iteration loop (Plan -> Review -> Repeat)

Use this bounded loop for Exercise 2 before moving to RED:

1. **Prompt a narrow slice** from [`assets/PROMPT.md`](assets/PROMPT.md) (**Lesson 1 — Exercise 2: TDD project setup (smoke validation)**): dependency install + test-runner readiness + temporary smoke check.
2. **Let the agent execute and explain** what it did, including evidence from test output.
3. **Review against acceptance criteria** (below), not against "how much code was generated."
4. **Refine the prompt and rerun** if any criterion fails.
5. **Stop at test-runner readiness** and continue to Exercise 3 for RED.

### Exercise 2 acceptance checklist (must pass)

- Test runner executes with `npm test` without introducing domain features.
- jsdom behavior is proven by observed test outcome (for example `localStorage` availability), not by broad feature implementation.
- Temporary smoke validation is removed after confirmation, or clearly marked as temporary.
- A reusable test template path is ready for Exercise 3 (for example `tests/models/*.test.ts` naming and imports from `src/` are explicit).

### Step 1 — Install dependencies

```bash
npm install
```

This installs TypeScript, Vitest, and jsdom (so tests can use `localStorage`).

### Step 2 — Verify the test runner (review-first)

Instead of hand-writing snippets in this exercise, use the **Lesson 1 — Exercise 2: TDD project setup (smoke validation)** section in [`assets/PROMPT.md`](assets/PROMPT.md) to request smoke-validation output details (path, runner proof, jsdom proof, and smoke-file cleanup note), then run:

`npm test`

If the checklist passes, your environment is ready and you can move to Exercise 3.

---

## Exercise 3: RED — Write Failing Tests

This is the core TDD step: **tests first, all red.** In a short **Plan** pass you lock **business requirements** and a **RED-only** test outline (skills carry the TDD detail). **Agent mode A** then adds the Vitest file plus **scaffolding-only** production code so `npm test` **runs** with **zero passes**. **Do not** hand-write that build yourself, and **do not** add real domain behavior until Exercise 4.

### Aligning this exercise to checklist outcomes

The reference plan lays out **`src/domain/`**, **`src/storage/`**, and mirrored tests under **`tests/domain/`**, etc. This lesson uses **`src/models/pet.ts`** and **`tests/models/pet.test.ts`** so the RED/GREEN steps fit on one screen. Both are valid; pick **one** layout per repo and use the same paths in your Exercise 3 plan.

If you already had an agent **implement the full reference plan**, you already have domain and persistence code — you will **not** get a clean RED phase unless you use a **fresh folder**, reset/remove generated files, or deliberately practice TDD on a **new** slice. For first-time practice, prefer bounded plan-iteration prompts through Exercise 2, then this exercise.

### This is the way: plan → review → repeat (then Agent RED)

Use a **deeper** loop than Exercise 2: cross-walk **business requirements**, **test intents**, and what **RED** means here (tests + scaffold, every assertion failing)—**RED only** in Plan mode.

1. In **Plan** mode (`/plan`, model **Auto**), use the **Lesson 1 — Pet model RED (Plan mode only)** block in [`assets/PROMPT.md`](assets/PROMPT.md). Refine **business requirements**, the **TDD — RED only** note, and the **test outline** until they read as one coherent handoff to the agent.
2. **Review** against the checklist below, focusing on requirement coverage and RED-state integrity rather than matching model wording.
3. **Refine** in Plan mode — **plan → review → repeat** until the checklist passes.

### Optional: keep a paper trail

If you use repo-root **`PLAN.md`** for your course artifacts, you may **append** the finalized Exercise 3 plan there after Phase 1. It is optional for this lesson flow; Agent mode only needs the approved text in chat or in that file.

### Exercise 3 acceptance checklist (must pass before Agent mode A)

- **Business requirements** list species, statuses, default status, id expectations, field rules, serialization expectation, and **every** exact validation error string the tests will assert on.
- **Test outline** names test and production paths, `describe` / `it` intents (constants, create, validate, serialization), and production **imports by symbol name** only.
- **RED only:** the plan describes failing tests plus **scaffolding-only** production code and `npm test` with **zero passes**—no step that implements correct domain behavior (that stays out of this exercise entirely).
- **Crosswalk:** each test intent maps to a requirement; shared error strings match **verbatim** where used.

### Agent mode A — RED build (tests + scaffolding)

Switch to **Agent** mode. Paste your approved Exercise 3 plan into the same thread if needed, then copy the **Lesson 1 — Pet model RED (Agent — tests + scaffolding)** block from [`assets/PROMPT.md`](assets/PROMPT.md). The agent adds **`tests/models/pet.test.ts`** and **`src/models/pet.ts`** **only** as scaffolding so the suite **runs**—then proves **every test fails**.

### Retire the Phase 1 hello slice

The green **hello** test from Phase 1 was only to prove the toolchain—it is not part of the pet model. **Remove `hello.test.ts`** (wherever your scaffold put it, for example under `tests/` or as `src/hello.test.ts`) **and** remove the matching hello **source** (`src/hello.ts`, `src/hello.tsx`, or the path your plan used). Iterate until those artifacts are gone so **`npm test`** is not reporting unrelated passes.

### Run the tests — they MUST fail

```bash
npm test
```

The suite should **execute** with **zero passing tests** (assertion failures or intentional throws from scaffold). **This is correct** for RED.

**Checkpoint:** Nothing should be green yet. If any test passes accidentally, fix the scaffold or tests in another Agent run—still no real domain logic until Exercise 4.

---

## Exercise 4: GREEN + REFACTOR — Make the Tests Pass

**Only after** Exercise 3 is honestly RED (scaffold in place, **all** tests still failing).

### Agent mode B — satisfy the tests

Switch to **Agent** mode. Copy the **Lesson 1 — Pet model GREEN (Agent — satisfy tests)** block from [`assets/PROMPT.md`](assets/PROMPT.md). Include your Exercise 3 **business requirements** (from `PLAN.md` or the plan you pasted) **and** the failing tests in context. **Do not** paste a full solution by hand first.

### After the first GREEN + REFACTOR iteration — amend the plan in Plan mode

Once you have completed **one** Agent pass that aimed at GREEN (and any immediate REFACTOR you did in the same thread), **stop** before asking the agent to keep building or to “fix” failing tests again.

Return to **Plan** mode (`/plan`, model **Auto**) and **extend the handoff** the same way you refined layout in Exercise 1: paste your current plan plus the **Lesson 1 — Test change policy (Plan mode, before further build)** block from [`assets/PROMPT.md`](assets/PROMPT.md). **Review** the updated plan so it explicitly includes the gate below, then continue any further Agent work with that amended plan in context.

**Test change gate (must appear in the plan before the next build):**

- **Do not change tests** to make green easier unless you **first stop**, write down **why** the test is wrong or must change (for example: the requirement was misunderstood, the asserted error string disagrees with the agreed spec, or the test duplicates another case), and **you as the developer explicitly approve** that change.
- Treat **test edits as design decisions**, not implementation details. If the agent proposes altering assertions, deleting cases, or weakening expectations, that proposal needs your **yes** on the stated reason—not a silent edit in Agent mode.

Only after that Plan-mode update (and your review) should you paste the GREEN prompt again or ask for another implementation pass.

### Run the tests — they MUST pass

```bash
npm test
```

If your `package.json` exposes a typecheck script, run it as well.

### Refactor (if needed)

With tests green, tidy duplication or unclear naming. Run `npm test` (and typecheck, if present) after every change.

---

## Recap

| Phase | What you did |
|-------|-------------|
| **Plan → review → repeat (Phase 1)** | Drafted `PLAN.md`, reviewed against the reference, refined in Plan mode (e.g. explicit `src/` vs `tests/` layout) until complete |
| **Plan → review → repeat (Pet slice)** | Short RED-only plan via [`assets/PROMPT.md`](assets/PROMPT.md) (**Lesson 1 — Pet model RED (Plan mode only)**); business requirements + test outline; optional append to `PLAN.md` |
| **Agent RED** | **Lesson 1 — Pet model RED (Agent — tests + scaffolding)** from `PROMPT.md` — tests + scaffold-only `src/models/pet.ts`; `npm test` with zero passes (optional commit/push) |
| **Agent GREEN** | **Lesson 1 — Pet model GREEN (Agent — satisfy tests)** from `PROMPT.md` — `src/models/pet.ts`; after the first GREEN+REFACTOR iteration, Plan mode + **Lesson 1 — Test change policy (Plan mode, before further build)** in `PROMPT.md` before further builds; `npm test` (and typecheck if present) green |
| **REFACTOR** | Cleaned up with confidence (tests as safety net) |

### Key takeaway

> The plan and the tests are the same thing at different levels of abstraction. The plan says *what* in English; the tests say *what* in code. Neither says *how* — that is the implementation's job, and it comes last.

---

## What's Next

In **Lesson 2**, you will encode project standards as **rules** and build the data storage layer (`PetStore`) using localStorage — again with TDD. The `Pet` model you just built becomes the foundation.
