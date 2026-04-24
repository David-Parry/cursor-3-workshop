# Week One Lesson: Developer → Architect Reviewer

## North star

**Mental model 1:** *”New requirement just landed. I am the architect. Let's plan.”*

**Mental model 2:** *”Cursor just submitted a PR. I am the reviewer.”*

You own **what** and **why**; agents own **how**, within guardrails you encode.

## Lessons folder contract

The `lessons/` track is the execution path for this week. Each lesson maps to one pillar and must start with a short Plan Mode prompt that produces a `PLAN.md` artifact before implementation work.

| Week source | Lessons file | Required artifact |
|-------------|--------------|-------------------|
| Pillar 1: Plan-first | `lessons/lesson-1-plan-first.md` | `PLAN.md` for the initial model scope |
| Pillar 2: Rules as architecture | `lessons/lesson-2-rules-as-architecture.md` | `PLAN.md` update showing rule constraints |
| Pillar 3: Skills as workflow | `lessons/lesson-3-skills-as-workflow.md` | `PLAN.md` update showing workflow automation constraints |
| Pillar 4: Hooks as guardrails | `lessons/lesson-4-hooks-as-guardrails.md` | `PLAN.md` update showing enforced guardrails |

Start `/plan` from `lessons/assets/PROMPT.md` (**Lesson 1 — Phase 1 plan (copy/paste)**; scaffold + hello). Because LLM outputs are non-deterministic, do not expect an exact matching draft; instead, review refinements by section completeness (for example sections, domain, and risks) and checklist fit.

**Team rules:** Org or team conventions can live in `.cursor/rules` too — for example a rule that tells the agent to run the **`qodo-get-rules`** skill (when installed and Qodo is configured for the linked project) before substantive coding; see Lesson 2.

### Four pillars (install Day 1, reuse all week)

1. **Plan-first** — **Plan Mode (Shift+Tab)**: research and a markdown plan *before* substantive edits; you approve or edit the plan, then execution proceeds.
2. **Rules as architecture** — `.cursor/rules/*.mdc` so standards are not re-negotiated every chat.
3. **Skills as workflow** — **Skills** (`.cursor/skills/*/SKILL.md`) are the **new commands**: durable, repo-local procedures the model follows when **rules** or context steer everyday work (e.g. test-first implementation). Prefer encoding repeatable prompts and SDLC steps as **skills** (plus rules that point at them) instead of ad-hoc saved chat snippets.
4. **Hooks as guardrails** — `.cursor/hooks.json` for deterministic scripts that run after specific agent actions (auto-format, run linters, block prohibited patterns). Unlike rules, hooks **cannot be ignored by the model** — they are enforced by the harness, making them the architect reviewer's strongest governance tool.

### Role progression

| Stage | You optimize for | Agent optimizes for |
|--------|------------------|---------------------|
| **Developer** | Speed, local edits | Implementation, file churn |
| **Senior / lead** | Scope, interfaces, tests | Refactors, consistency with rules |
| **Architect reviewer** | Invariants, risk, blast radius | Evidence (diffs, tests, traces), not vibes |

Every day ends with a **15–30 minute “reviewer chair”**: approve or reject with written rationale tied to rules and risks.

---

## Four-day syllabus

### Day 1 — AI-native engineering (workflows, skills, pipelines)

**Outcomes**

- Explain the shift from chat → **system** (rules, skills, hooks, plan-first, verification).
- Use Cursor **Plan Mode (Shift+Tab)** before non-trivial work.
- Draft a **minimal rules pack** (style, security, testing expectations).
- Understand the four-layer customization model: **Rules** (behavioral) → **Skills** (complex workflows, agent-invocable) → **Commands** (simple manual triggers) → **Hooks** (deterministic enforcement).

**Agenda fit**

- **Concept (10:45–11:15):** The four pillars; PR reviewer mindset; fresh context and small tasks vs one endless thread.
- **Demo (11:15–12:00):** Same story twice: (A) jump straight to code, (B) plan → rules visible → skill auto-invoked for tests → hook enforces lint → verify.
- **Hands-on (1:00–2:30):** Pairs pick a small bug/feature in a sample repo; **must** produce a short plan artifact (markdown in repo or pasted), then implement; create at least **one skill** (e.g. a testing skill the agent invokes during implementation); **reviewer** in pair signs off using a checklist (tests, security, scope).
- **Discussion (2:45–3:30):** Speed vs governance; what belongs in rules vs skills vs hooks vs one-off prompts.

**Architect reviewer checkpoint:** Reject changes that skip **plan** or **verification**; require traceability: “which rule / requirement does this satisfy?”

---

### Day 2 — MCP architecture (systems as AI tools)

**Outcomes**

- Describe MCP: host, server, tools/resources, trust boundaries.
- Connect **one** MCP server safely (read-only first); observe tool calls.
- Relate “platform vs isolated endpoint” to **reviewable integrations**.

**Hands-on**

- Stand up or attach a **read-only** MCP tool (e.g. docs, issue tracker read, internal catalog).
- Exercise: agent must **quote** which tool output drove a design decision (reviewer demands provenance).

**Architect reviewer checkpoint:** Threat model: data flow, secrets, PII, exfiltration; gate merge on allowed tools and environment.

---

### Day 3 — Structured agent design (predictability, validation)

**Outcomes**

- **Structured prompts:** goals, constraints, acceptance tests, stop conditions.
- **Validation loop:** unit tests, linters, CI, human review on interfaces.
- Map **Cursor agent modes** to workflow roles: research / plan vs execution vs review (see *Cursor agents and modes* below).

**Hands-on**

- Build a **small agentic workflow** (even if simulated): e.g. narrow research chat → Plan Mode → Agent execution → tests → `/review` checklist.
- Optional: skim **[GitHub spec-kit](https://github.com/github/spec-kit)** — spec → tasks → PR (Cursor-friendly spec-driven flow).

**Architect reviewer checkpoint:** Interface review: public API, events, schemas; no merge without “what breaks if we change this?”

---

### Day 4 — Applied team activity + presentations

**Outcomes**

- End-to-end **team** delivery with **design review** and demo.
- Quiz reinforces vocabulary: MCP, rules, plan mode, tool permissions, reviewer duties.

**Activity**

- **Part 1:** Problem framing, plan, rules touch-up, MCP/tool boundaries.
- **Part 2:** Build, test, CI green, **PR packet** (summary, risk, rollback).
- **Presentations:** 5–7 min + 3 min Q&A; rotating **reviewers** score: correctness, security, operability, maintainability.

---

## Topic instructions (how to teach)

### 1. Plan-first

- **Teach:** No code until there is a **testable statement of done** and a **short plan** (files likely touched, risks, rollback).
- **Do:** Pair exercise: swap plans and **red-team** them for 5 minutes.

### 2. Rules

- **Teach:** Rules are **non-negotiable context**; Cursor rule types: Always, Auto, Agent-requested, Manual.
- **Do:** Each team adds **one** security rule and **one** testing rule; next task must violate neither.

### 3. Skills as workflow

- **Teach:** Skills (`.cursor/skills/*/SKILL.md`) are **your team’s SDLC encoded for agents** — multi-step workflows the model reads when a **rule** (or context) steers everyday work toward that path. **Skills are the new commands:** anything you would re-type or stash as a saved prompt belongs in a skill when it encodes a real workflow. Use Cursor’s skill authoring flow (for example `/create-skill`) when you need a new repo-local skill.
- **Do:** Author a **repo-local TDD skill** (for example `.cursor/skills/tdd/SKILL.md`) and a **Cursor rule** that points at it when `src/` or `tests/` change (with **WARNING-only** fallback if the file is missing). Discuss: why long workflows belong in a skill file, not in chat memory or one-off slash text.

### 4. Hooks

- **Teach:** Hooks (`.cursor/hooks.json`) are deterministic scripts the harness runs after specific agent actions. Unlike rules (which the model *may* disregard), hooks are **enforced** — the architect reviewer's strongest automated governance tool. Examples: auto-format on save, run linter after edits, block commits without test files, reject prohibited patterns.
- **Do:** Add one hook that runs tests after any edit to `src/`; observe that the agent cannot bypass it. Discuss: "rules suggest, hooks enforce."

### 5. Context hygiene

- **Teach:** New chat per logical task; @-files sparingly; prefer rules + narrow scope.
- **Do:** Compare “time to first wrong answer” with bloated vs crisp context.

### 6. Verification

- **Teach:** AI output is **draft** until tests/CI/reviewer say otherwise.
- **Do:** CI must pass for “done”; reviewer samples one edge case not covered by tests.

### 7. Cursor agents and modes (orchestration)

Cursor 3 centers the **Agents Window** (`Cmd+Shift+P` → Agents Window): a dedicated full-screen workspace for running and managing AI agents, separate from the editor. This is the defining Cursor 3 feature. Teach these four modes (switchable via `Cmd+.` / `Ctrl+.` or `Shift+Tab`):

- **Agent Mode** (default) — the primary working mode: edits files, runs terminal commands, searches codebase, iterates until done.
- **Ask Mode** — read-only exploration: searches codebase, answers questions, no edits. Cursor's docs say developers should use this "far more often than you probably are." Ideal for the **scout/research** phase.
- **Plan Mode (Shift+Tab)** — deliberation before execution: researches codebase, asks clarifying questions, creates a reviewable implementation plan before writing code. Save plans to the repo for team review.
- **Debug Mode** — hypothesis-driven bug fixing: generates hypotheses, adds temporary log statements, asks you to reproduce, uses captured runtime info to pinpoint root cause. Teach this as the **structured** alternative to "just fix it."

**Agents Window capabilities:**

- **Parallel agents:** Unlimited parallel agent orchestration — dispatch separate agents on separate tasks (e.g. one maps `auth/`, one maps `billing/`), then synthesize as the architect reviewer.
- **Worktrees** (`/worktree`): First-class Git worktree support — each agent works in an isolated copy of the repo. File edits cannot collide. Automatic cleanup after result selection.
- **Background / cloud agents:** Start a task locally, push to a cloud sandbox to continue running, pull results back when done.
- **Best-of-N** (`/best-of-n`): Submit a prompt to multiple models, each in its own worktree, for side-by-side comparison.
- **Design Mode** (`Cmd+Shift+D`, Agents Window only): Click on live UI elements in a browser preview; the agent receives component tree, styles, and context. Best for visual/UI-heavy work.

**Do:** Treat automated PR review or CI comments as **advisory**; the human reviewer still decides what ships.

---

## Cursor agent roles (conceptual map)

Use **different chats or agent runs** for different jobs—same spirit as a well-run team, without mixing “explorer” and “builder” in one muddy thread.

| Role | Purpose | When to use | Example prompt pattern |
|------|---------|-------------|-------------------------|
| **Scout / research** | Map structure, find symbols, list call sites | Unknown area of repo; before Plan Mode | “List entrypoints under `src/services/` and where env is loaded. Cite file paths only; no edits.” |
| **Planner** | Break down work, risks, rollback, test strategy | Any non-trivial or cross-cutting change | Plan Mode: “Plan migration from X to Y; include rollback and acceptance tests.” |
| **Builder** | Implement, refactor, fix | After plan approval; scope is explicit | “Implement section 2 of the plan only; run tests; do not expand scope.” |
| **Reviewer** | Challenge design, security, tests | Before merge; or via `/@arch-review` skill | “Review this diff against `.cursor/rules`; list must-fix vs nice-to-have.” |

**Stretch (Day 3–4):** Encode a **reviewer rubric** as a skill (`.cursor/skills/arch-review/SKILL.md`) so every PR gets the same checklist — auto-invocable by the agent via rules or context, not buried in chat history.

---

## Prework (participants)

- Install and configure **Cursor IDE**
- **GitHub** access and clone permissions
- **API key** provisioning
- Connectivity verified (especially virtual)
- **Sample repo** ready to clone so Day 1 is not lost to tooling

### Validate your environment

Run the environment check script for your OS. It verifies Cursor 3+, Git, Python 3.12+, Poetry 2.x, Docker, and all embedded project dependencies — no repo clone required.

**macOS / Linux:**

```bash
bash scripts/check-dev-environment.sh
```

**Windows (PowerShell):**

```powershell
.\scripts\Check-DevEnvironment.ps1
```

Both scripts print a `MISSING OR NOT LATEST` summary at the end. Resolve all listed items before Day 1. Use the `--WarnOnly` / `-WarnOnly` flag to see the full list without a non-zero exit code:

```bash
# macOS / Linux
bash scripts/check-dev-environment.sh --warn-only

# Windows
.\scripts\Check-DevEnvironment.ps1 -WarnOnly
```

---

## Graduation: what “architect reviewer” means

A participant can, without prompting:

1. Produce or demand a **plan** with **acceptance tests** and **risks**.
2. Point to **which rule** enforced a decision; distinguish when a **skill** or **hook** is the right enforcement layer.
3. Run a **verification story** (tests/CI + spot-check); explain why hooks guarantee what rules cannot.
4. Use **separate agent modes** (Ask for research, Plan for deliberation, Agent for execution, Debug for root-cause analysis)—not one generic chat for everything.
5. Leverage **Agents Window** capabilities: parallel agents, worktrees for isolation, background/cloud agents for async work.
6. On Day 4, **chair a review**: approve, request changes, or escalate with **specific** file-level feedback.

---

## Reference links (Cursor)

| Topic | URL |
|--------|-----|
| Plan Mode (Cursor) | https://cursor.com/blog/plan-mode |
| Rules | https://docs.cursor.com/context/rules |
| Skills | https://cursor.com/help/customization/skills |
| Agent best practices | https://cursor.com/blog/agent-best-practices |
| Background agents | https://docs.cursor.com/en/background-agent |
| Cursor 3.0 changelog | https://cursor.com/changelog/3-0 |
| Cursor 2.4 changelog (skills) | https://cursor.com/changelog/2-4 |

---

*Document version: 5 — Skills framed as the primary replacement for ad-hoc command-style prompts; Pillar 3 lesson renamed to skills-as-workflow; reference table drops separate “custom commands” row in favor of skills.*
