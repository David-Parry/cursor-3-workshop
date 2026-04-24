# Lesson 2: Rules as Architecture

> **Pillar 2:** *"Standards are not re-negotiated every chat."*

## Overview

In this lesson you will encode your team's standards as **Cursor rules** — files that live in the repo and are automatically loaded into every AI chat session. Rules make decisions durable: naming conventions, testing requirements, and architectural boundaries are stated once and enforced everywhere.

You will apply this by building the **PetStore** — a localStorage-backed data layer — using TDD, with rules guiding every decision.

By the end of this lesson you will have:
- **Five** Cursor rules under `.cursor/rules/`: **living `PLAN.md`**, **TDD skill gate** (points at `.cursor/skills/tdd/SKILL.md` — you will author that file in Lesson 3; until then the rule should emit a WARNING and continue), **`qodo-rules-get`** (copied from this course repo's [rules/qodo-rules-get.mdc](../rules/qodo-rules-get.mdc) when the Qodo skill and config exist), plus **testing** and **no-server** for the PetStore exercise
- A `PetStore` class built with TDD that persists pets to localStorage (tests and implementation produced via **plan-first prompts** in [assets/PROMPT.md](assets/PROMPT.md), not pasted from this lesson)
- Proof that rules shaped the implementation and that **rules + skills** compose (rules trigger; skills instruct the workflow)

**Prerequisite:** Lesson 1 complete (Pet model with passing tests).

## Session setup (required)

Before running lesson commands, work from the same project root created in Lesson 1:

```bash
cd tdd-dayone
```

## Week-one alignment

**Rules as repeatable work** — Cursor rules are checklists the agent applies every session so teammates do not rely on memory for tribal workflow steps. Keep the **same structure** across project rules (template in this exercise): Purpose → When this applies → Must / Must not → Verification → optional Skill gate.

**Skill gate (convention for rules)** — When everyday triggers match (implement, refactor, fix), a rule may require: read and follow `<path>/SKILL.md`. If that file is **missing**, emit an explicit **WARNING**, **do not block** the task, and **do not pretend** the skill ran.

**Team rules example (Qodo)** — The canonical behavior for when to fetch org rules, how to fall back if the skill or API key is missing, and how to apply severities lives in this repository at [rules/qodo-rules-get.mdc](../rules/qodo-rules-get.mdc). After you copy that file into your project as `.cursor/rules/qodo-rules-get.mdc`, Cursor loads it like any other rule.

---

## Exercise 1: Create Project Rules

Rules live in `.cursor/rules/` inside your project. Each rule file uses the `.mdc` extension and contains YAML frontmatter plus body text.

Use the **same skeleton in every rule** so the agent (and humans) get a predictable scan:

1. **Purpose** — one sentence.
2. **When this applies** — everyday triggers (files, tasks, lifecycle moments).
3. **Must / Must not** — concrete behaviors.
4. **Verification** — what to run or read to confirm compliance.
5. **Skill gate** (optional) — path to `SKILL.md`; if missing: **WARNING only**, do not block, do not pretend the skill ran.

### Step 1 — Create the rules directory

```bash
mkdir -p .cursor/rules
```

### Step 2 — Living plan document (no skill)

This rule does **not** invoke a skill. It encodes **merge hygiene** for `PLAN.md`: prefer dated sections or a short delta plus a link when plans are huge.

Create `.cursor/rules/living-plan.mdc`:

```markdown
---
description: Maintain PLAN.md as the living record of approved plans
alwaysApply: true
---

# Purpose
Keep one durable planning document at the repo root so decisions are traceable without relying on chat memory.

# When this applies
Whenever a plan is **completed**, **approved**, or **revised** (including Plan Mode output the user accepts).

# Must
- Ensure the repository root has `PLAN.md`.
- If `PLAN.md` does not exist, **create** it and record the approved plan content there.
- If `PLAN.md` exists, **append or integrate** under a clear heading (for example ISO date plus a short scope title) so the file stays a single evolving history.
- For **large** plans: do **not** paste the entire plan dump on every refresh. Prefer **dated sections** that capture only what changed, or a **concise delta** (what changed versus the previous entry) plus a **link** to the Plan Mode transcript, chat thread, or other artifact that holds the full text.
- Keep the file readable: newest material easy to find.

# Must not
- Leave the repo without an updated `PLAN.md` after the user approves a plan that affects this codebase.

# Verification
- Confirm `PLAN.md` exists at the repo root and reflects the latest approved plan or delta.

# Skill gate
None.
```

### Step 3 — TDD workflow via project skill (skill gate)

This rule **invokes** the multi-step workflow in `.cursor/skills/tdd/SKILL.md`. You will **create** that file in Lesson 3. Until then, the Skill gate below is the whole point: **WARNING, not block.**

Create `.cursor/rules/tdd-skill.mdc`:

```markdown
---
description: Run test-first workflow via the repo TDD skill when code or tests change
globs: ["src/**/*.ts", "tests/**/*.ts"]
alwaysApply: true
---

# Purpose
Make test-first delivery the default whenever implementation work touches source or tests.

# When this applies
Whenever you **add**, **update**, or **remove** production code under `src/` or tests under `tests/`.

# Must
- If `.cursor/skills/tdd/SKILL.md` exists, read it and follow its workflow for this change (including updating or removing tests when code is removed).
- Run `npm test` before considering the change complete.

# Skill gate
- **Path:** `.cursor/skills/tdd/SKILL.md`
- If the file **does not exist**, emit a clear **WARNING** (for example: "TDD skill missing at `.cursor/skills/tdd/SKILL.md` — continuing without it"), then continue. **Do not block.** **Do not** claim you followed the TDD skill.

# Verification
- `npm test` passes after the change (unless the user explicitly accepts a red state for a teaching moment).
```

### Step 4 — Qodo org rules (`qodo-rules-get`)

Do **not** author this rule from scratch. Copy the course file into your lesson project so Cursor picks it up as a project rule:

- **Source (this training repo):** [rules/qodo-rules-get.mdc](../rules/qodo-rules-get.mdc)
- **Destination (your `tdd-dayone` project):** `.cursor/rules/qodo-rules-get.mdc`

From a terminal, when your current directory is `tdd-dayone` and `AI_NATIVE` is the path to your clone of **ai-native-engineering**, you can run:

```bash
cp "$AI_NATIVE/rules/qodo-rules-get.mdc" .cursor/rules/qodo-rules-get.mdc
```

Adjust the source path if your folders are laid out differently; a symlink also works if you keep both repos on the same machine.

### Step 5 — Testing rule

Create `.cursor/rules/testing.mdc`:

```markdown
---
description: Testing standards for the petstore project
globs: ["src/**/*.ts", "tests/**/*.ts"]
alwaysApply: true
---

# Purpose
Keep tests aligned with modules and behavior-focused.

# When this applies
Whenever you add or change code under `src/` or `tests/`.

# Must
- Every module in `src/` MUST have a corresponding test file in `tests/` with the same directory structure.
- Test files MUST be named `<module>.test.ts`.
- Tests MUST follow Arrange-Act-Assert; use `describe` / `it`; descriptions start with "should".
- Test the public API only; do not test private implementation details.
- Every new function MUST have at least one happy-path, one edge-case, and one error/validation test when applicable.
- Run `npm test` before considering any task complete.

# Verification
- `npm test` passes; file pairs under `src/` and `tests/` match the layout above.

# Skill gate
None (TDD sequencing lives in `.cursor/skills/tdd/SKILL.md` via `tdd-skill.mdc`).
```

### Step 6 — No-server rule

Create `.cursor/rules/no-server.mdc`:

```markdown
---
description: Architectural boundary — no server calls allowed
globs: ["src/**/*.ts"]
alwaysApply: true
---

# Purpose
Keep this codebase browser-only and localStorage-backed.

# When this applies
Whenever you edit or add files under `src/`.

# Must not
- Use `fetch`, `XMLHttpRequest`, `axios`, or any HTTP client.
- Import modules that perform network I/O or reference remote APIs, URLs, or server routes.

# Must
- Persist data only through `localStorage` (or in-memory structures used for tests).
- Use Promises or `setTimeout` for async behavior — not the network.

# Verification
- `grep -rE 'fetch|XMLHttpRequest|axios' src/` returns no matches in production paths.

# Skill gate
None.
```

### Why rules matter

Without rules, every AI chat session starts from zero. The agent might use `fetch`, name files inconsistently, or skip tests. Rules are **repeatable tasks encoded once** — they travel with the repo, not with a person's memory. Pairing a **rule** (when to act) with a **skill** (how to execute a long workflow) is how you get both **coverage** and **depth**.

**Checkpoint:** Read all **five** rules. Confirm you understand which ones use a **Skill gate** and what happens when the skill file is missing (**WARNING**, continue).

### Plan refresh checkpoint

Before implementing `PetStore`, use Plan Mode (Shift+Tab) or `/plan` and update `PLAN.md` per **`living-plan.mdc`** (dated section or delta + link if the plan is large). The plan content should:

- Reference **`living-plan`**, **`tdd-skill`**, **`qodo-rules-get`**, **`testing`**, and **`no-server`** as constraints.
- Note that `.cursor/skills/tdd/SKILL.md` may not exist until Lesson 3 — expect the TDD rule to warn until then.
- LLM output is non-deterministic, so do not expect exact sample wording; keep sections complete (Goal, Tooling, Domain Model table, Acceptance Criteria, Risks, Rollback) and use [assets/PROMPT.md](assets/PROMPT.md) for **Lesson 2 — PetStore** plan and agent handoffs.

---

## Exercise 2: RED — PetStore (plan → review → repeat)

The **`PetStore`** is a class that wraps `localStorage` to provide typed CRUD operations for **`Pet`** values from Lesson 1. This exercise does **not** paste tests into the lesson: you lock requirements and a test outline in **Plan mode**, then hand off to **Agent mode** using copy/paste blocks from [assets/PROMPT.md](assets/PROMPT.md) — the same rhythm as [Lesson 1 Exercise 3](lesson-1-plan-first.md#exercise-3-red--write-failing-tests).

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

1. In **Plan** mode (`/plan`, model **Auto**), open [assets/PROMPT.md](assets/PROMPT.md) and use the section **Lesson 2 — PetStore RED (Plan mode only)**. Refine **business requirements**, the **TDD — RED only** note, and the **test outline** until they read as one coherent handoff.
2. **Review** against the checklist below, prioritizing section completeness and requirement coverage over exact phrasing.
3. **Refine** in Plan mode — **plan → review → repeat** until the checklist passes.

### Exercise 2 acceptance checklist (must pass before Agent mode)

- **Business requirements** cover save, overwrite-by-id, persistence across new `PetStore` instances, `getById` for missing ids, `getAll` (empty and multiple), `delete` (success, false when missing, isolation), and **`localStorage` key `petstore_pets`** with JSON array shape after a save.
- **Test outline** names `tests/store/pet-store.test.ts` and `src/store/pet-store.ts`, lists `describe` / `it` **intents** (not full TypeScript), and imports **by symbol name** from the Lesson 1 `Pet` module.
- **RED only:** the plan states that the next Agent step adds the full Vitest file plus **scaffolding-only** `PetStore` production code so `npm test` **runs** with **every PetStore test failing** — no step that implements correct store behavior in this exercise.
- **Crosswalk:** each test intent maps to a requirement; Lesson 1 `Pet` tests are expected to stay green after the Agent run.

### Agent mode — RED build (tests + scaffolding)

Switch to **Agent** mode. Paste your approved Exercise 2 plan into the thread if needed, then use the **Lesson 2 — PetStore RED (Agent — tests + scaffolding)** block from [assets/PROMPT.md](assets/PROMPT.md).

### Verify RED

Run:

```bash
npm test
```

Confirm the PetStore suite is present and **failing**, while Lesson 1 Pet model tests still **pass**.

---

## Exercise 3: GREEN + REFACTOR — Implement PetStore

Implement the store so every test from Exercise 2 passes. Let your **rules** guide decisions:

- **`no-server.mdc`** → `localStorage` only; no network clients.
- **`testing.mdc`** → tests already define behavior; keep `describe` / `it` with **should**.
- **`tdd-skill.mdc`** → if `.cursor/skills/tdd/SKILL.md` exists from an early Lesson 3 install, follow it; otherwise expect a **WARNING** in the transcript until Lesson 3.

### Agent mode — GREEN

Use **Lesson 2 — PetStore GREEN (Agent — satisfy tests)** from [assets/PROMPT.md](assets/PROMPT.md) only after RED is honest (`npm test` runs with **zero passing** PetStore tests).

Refactor in small steps if needed; keep tests green.

### Verify GREEN

```bash
npm test
```

All tests — Pet model and PetStore — should pass.

---

## Exercise 4: Verify the Rules Held

This is the **architect reviewer** step. Go through the checklist:

| Rule | Check | Pass? |
|------|-------|-------|
| `living-plan.mdc` | Does `PLAN.md` exist and include this PetStore planning pass (or a delta + link per the rule)? | |
| `tdd-skill.mdc` | If `.cursor/skills/tdd/SKILL.md` is missing, did the agent **warn** (not block) as specified? If present, was test-first behavior followed? | |
| `qodo-rules-get.mdc` | If Qodo is unavailable, was work unblocked with a short note? If available, were fetched rules acknowledged? | |
| `testing.mdc` | Does `pet-store.ts` have a matching `pet-store.test.ts`? | |
| `testing.mdc` | Does every public method have happy-path, edge-case, and error tests? | |
| `testing.mdc` | Are tests using `describe`/`it` with "should" descriptions? | |
| `no-server.mdc` | Search for `fetch`, `XMLHttpRequest`, `axios` in `src/` — zero results? | |
| `no-server.mdc` | Is all persistence through `localStorage`? | |

### Verify with a quick grep

```bash
# Should return zero results
grep -r "fetch\|XMLHttpRequest\|axios" src/
```

**Checkpoint:** If any rule was violated, fix it now. This is what an architect reviewer does — they verify that standards held, not just that the code "works."

---

## Recap

| What you built | Why |
|---------------|-----|
| `.cursor/rules/living-plan.mdc` | `PLAN.md` stays a living document with merge hygiene |
| `.cursor/rules/tdd-skill.mdc` | Everyday code changes route through the TDD skill (or WARN) |
| `.cursor/rules/qodo-rules-get.mdc` | Copied from course [rules/qodo-rules-get.mdc](../rules/qodo-rules-get.mdc); org standards via Qodo when configured |
| `.cursor/rules/testing.mdc` | Testing standards are explicit |
| `.cursor/rules/no-server.mdc` | Architectural boundary encoded |
| `src/store/pet-store.ts` | localStorage CRUD, built with TDD |
| `tests/store/pet-store.test.ts` | Every method tested, rules verified |

### Key takeaway

> Rules are architecture decisions that survive context switches. When you encode "no server calls" as a rule, every agent session, every new teammate, every future-you starts with that boundary already in place. Rules don't prevent mistakes — they make mistakes visible.

---

## What's Next

In **Lesson 3**, you will create `.cursor/skills/tdd/SKILL.md` so the **`tdd-skill.mdc`** rule has a real workflow to load, and you will build the `PetService` business logic layer on top of the store you just created.
