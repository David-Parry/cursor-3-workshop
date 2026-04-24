# Lesson 4: Hooks as Guardrails

> **Pillar 4:** *"Rules suggest, hooks enforce."*

## Overview

In this lesson you will create **hooks** — deterministic scripts that the Cursor harness runs after specific agent actions. Unlike rules (which the model *may* disregard), hooks are **enforced by the harness** and cannot be bypassed. They are the architect reviewer's strongest automated governance tool.

You will build the final layer of the petstore — the **PetUIService** (display logic, filtering, sorting) — with TDD, while hooks automatically run tests after every edit.

By the end of this lesson you will have:
- A `.cursor/hooks.json` configuration with test and lint hooks
- A `PetUIService` built with TDD for display/presentation logic
- A complete, fully-tested petstore application
- All code pushed to the `complete` branch

**Prerequisite:** Lessons 1–3 complete (Pet model + PetStore + PetService with passing tests).

## Session setup (required)

Before running lesson commands, work from the same project root created in Lesson 1:

```bash
mkdir -p tdd-dayone
cd tdd-dayone
```

## Week-one alignment

**Rules as repeatable work** — Cursor rules are checklists the agent applies every session so teammates do not rely on memory for tribal workflow steps. Keep the **same structure** across project rules (template: Lesson 2, Exercise 1): Purpose → When this applies → Must / Must not → Verification → optional Skill gate.

**Skill gate (convention for rules)** — When everyday triggers match (implement, refactor, fix), a rule may require: read and follow `<path>/SKILL.md`. If that file is **missing**, emit an explicit **WARNING**, **do not block** the task, and **do not pretend** the skill ran.

**Team rules example** — If the **`qodo-get-rules`** skill is present at `~/.agents/skills/qodo-get-rules/SKILL.md` and Qodo is configured for this machine (`QODO_API_KEY` or `API_KEY` in `~/.qodo/config.json`) **and** the repo is linked to Qodo org rules, load relevant Qodo rules before substantive planning or coding; otherwise state that Qodo rules were skipped and continue (**no hard stop**).

---

## Exercise 1: Create Hooks

Hooks live in `.cursor/hooks.json` at the project root. Each hook specifies a trigger event and a shell command to run.

### Step 1 — Create the hooks file

Create `.cursor/hooks.json` in the project root (`tdd-dayone`):

```json
{
  "hooks": [
    {
      "name": "run-tests-on-src-change",
      "description": "Automatically run tests after any edit to src/ files",
      "event": "on_file_edit",
      "pattern": "src/**/*.ts",
      "command": "npm test",
      "blocking": true,
      "timeout": 30000
    },
    {
      "name": "run-tests-on-test-change",
      "description": "Run tests after test file edits to catch regressions",
      "event": "on_file_edit",
      "pattern": "tests/**/*.ts",
      "command": "npm test",
      "blocking": true,
      "timeout": 30000
    },
    {
      "name": "block-server-calls",
      "description": "Reject any file containing fetch, XMLHttpRequest, or axios",
      "event": "on_file_edit",
      "pattern": "src/**/*.ts",
      "command": "! grep -rn 'fetch\\|XMLHttpRequest\\|axios\\|http://' src/",
      "blocking": true,
      "timeout": 5000
    }
  ]
}
```

### Understanding the hooks

| Hook | What it does | Why it matters |
|------|-------------|----------------|
| `run-tests-on-src-change` | Runs `npm test` after any `src/` file is edited | Catches regressions immediately — the agent cannot "forget" to run tests |
| `run-tests-on-test-change` | Runs `npm test` after test file edits | Ensures new tests actually run and pass |
| `block-server-calls` | Greps for forbidden patterns in `src/` | Enforces the no-server architectural boundary — not as a suggestion, but as a gate |

### Rules vs hooks — the key distinction

| | Rules | Hooks |
|---|-------|-------|
| **Enforced by** | The AI model (may ignore) | The harness (cannot ignore) |
| **When** | During generation | After agent actions |
| **Failure mode** | Agent may violate silently | Build/edit fails visibly |
| **Best for** | Style, conventions, guidance | Hard constraints, verification |

**Think of it this way:** Rules are like code review comments — the developer *should* follow them. Hooks are like CI gates — the build *will* fail if they are violated.

### Plan refresh checkpoint

Before implementing `PetUIService`, use Plan Mode or `/plan` and update `PLAN.md` per **`living-plan.mdc`** (dated section or delta + link if the plan is large). The plan should:

- Include hook enforcement constraints (`npm test` on edits, prohibited server-call patterns).
- LLM output is non-deterministic, so do not expect an exact wording match; review the plan by required sections and whether hook constraints and rollback steps are clearly captured.
- Add rollback steps that mention hook config files and UI-layer files.
- Reference [assets/PROMPT.md](assets/PROMPT.md), especially the **Lesson 4 — Hooks guardrails** plan/build blocks, if you want a plan-first handoff where hook creation happens in Agent mode.

---

## Exercise 2: RED — Write Failing Tests for PetUIService

The `PetUIService` handles display and presentation logic — formatting pet data for display, filtering, sorting, and computing aggregate stats. It depends on `PetService`.

Use [assets/PROMPT.md](assets/PROMPT.md) and run the **Lesson 4 — PetUIService RED (Agent — tests + scaffolding)** prompt entry.

### Run the tests

```bash
npm test
```

The `PetUIService` tests should all fail. Previous tests should still pass.

> **Note:** If you had hooks active in Cursor, they would have auto-run `npm test` the moment you saved the test file — catching failures immediately, no manual step needed.

---

## Exercise 3: GREEN + REFACTOR — Implement PetUIService

Use [assets/PROMPT.md](assets/PROMPT.md) and run the **Lesson 4 — PetUIService GREEN (Agent — satisfy tests + refactor)** prompt entry.

### Run the tests

```bash
npm test
```

All tests across all four layers should pass. With hooks active, this verification would have happened automatically after every save.

---

## Exercise 4: Final Integration

You have now built the complete petstore application across four lessons. Let's verify everything works together.

### Step 1 — Run the full test suite

```bash
npm test
```

Expected output: all tests pass across four test files:
- `tests/models/pet.test.ts` — Pet model (Lesson 1)
- `tests/store/pet-store.test.ts` — PetStore (Lesson 2)
- `tests/services/pet-service.test.ts` — PetService (Lesson 3)
- `tests/ui/pet-ui-service.test.ts` — PetUIService (Lesson 4)

### Step 2 — Verify all four pillars are in place

| Pillar | Artifact | Location |
|--------|----------|----------|
| Plan-first | Living domain plan | `PLAN.md` |
| Rules | living-plan, tdd-skill, qodo-rules-get, testing, no-server | `.cursor/rules/*.mdc` |
| Skills | TDD workflow | `.cursor/skills/tdd/SKILL.md` |
| Hooks | Auto-test, block-server | `.cursor/hooks.json` |

### Step 3 — Run the architect review

Open **Ask Mode** or a fresh chat as **reviewer** (no edits). Walk a checklist against **rules**, **`PLAN.md`**, and **`npm test`** — for example:

- **Plan:** Does `PLAN.md` reflect the UI layer and hook work (or a delta + link per `living-plan.mdc`)?
- **Rules:** `no-server`, `testing`, `tdd-skill` (skill present), `qodo-rules-get` (if applicable).
- **Hooks:** Do `src/` edits still run tests and block forbidden patterns?
- **Tests:** Four test files green; any gaps in edge cases?

State **APPROVE** or **REQUEST CHANGES** with specifics. This is your graduation exercise — you are now the architect reviewer using encoded plans, rules, and skills, not ad-hoc chat improvisation.

### Step 4 — Create the `complete` branch

Once all tests pass and the review is clean:

```bash
git checkout -b complete
git add .
git commit -m "Complete petstore TDD project — all four pillars"
git checkout trunk
```

The `complete` branch now contains the fully working application. Students can check it out at any time to see the final state.

---

## Full Architecture Review

```
┌─────────────────────────────────────────────┐
│                 PetUIService                 │  Lesson 4
│  formatPetCard · filterBySpecies · sortPets  │  (Hooks)
│  getPetStats                                 │
├─────────────────────────────────────────────┤
│                 PetService                   │  Lesson 3
│  addPet · findPet · updatePet · removePet    │  (TDD skill)
│  searchPets · listPets                       │
├─────────────────────────────────────────────┤
│                 PetStore                     │  Lesson 2
│  save · getById · getAll · delete            │  (Rules)
│  [localStorage]                              │
├─────────────────────────────────────────────┤
│                 Pet Model                    │  Lesson 1
│  createPet · validatePetInput                │  (Plan-first)
│  Pet · PetInput · Species · PetStatus        │
└─────────────────────────────────────────────┘
```

Each layer:
- Was **planned** before code was written (Pillar 1)
- Follows encoded **rules** for testing and architecture (Pillar 2)
- Was built using the TDD **skill** workflow: RED → GREEN → REFACTOR (Pillar 3)
- Is protected by **hooks** that enforce tests and boundaries automatically (Pillar 4)

---

## Recap

| Lesson | Pillar | What you built | TDD Layer |
|--------|--------|---------------|-----------|
| 1 | Plan-first | PLAN.md + Pet model | Types, validation, factory |
| 2 | Rules as architecture | .cursor/rules + PetStore | localStorage CRUD |
| 3 | Skills as workflow | `.cursor/skills/tdd/SKILL.md` + PetService | Business logic |
| 4 | Hooks as guardrails | hooks.json + PetUIService | Display, filtering, stats |

### Key takeaway

> The four pillars work together as a system. Plans define *what*. Rules encode *how*. **Skills** automate *the workflow* — they are the **new commands** (repeatable, repo-local). Hooks enforce *the boundaries*. Together, they make AI-assisted development predictable, reviewable, and safe — because the architect reviewer has tooling, not just opinions.

---

## Graduation

You can now:
1. Produce a **plan** with acceptance tests and risks before writing code
2. Encode **rules** that guide every agent session and survive context switches
3. Author **skills** for long workflows (for example `.cursor/skills/tdd/SKILL.md`) and use **rules** to trigger when they apply — **skills are the new commands** for repeatable SDLC text in the repo
4. Set up **hooks** that enforce hard constraints the model cannot bypass
5. Build a complete application layer by layer using **TDD** — red, green, refactor
6. **Review** as an architect: verify rules held, tests pass, boundaries intact
