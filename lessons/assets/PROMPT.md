# Shared plan prompts (Lessons 1–4)

Use with `/plan` and model **Auto** unless a section says otherwise.

## Lesson 1 — Standard header rules

- Start every section with a clear section title
- Use one topic per section to keep iteration diffs easy to review
- Keep section titles exactly as listed in the template

## Lesson 1 — Phase 1 plan (copy/paste)

Use with `/plan` and model **Auto** for Lesson 1 Exercise 1 (tooling + hello-world plan).

```text
Goal
Using the `typescript-advanced-types` and `tdd` skills, produce PLAN.md for Phase 1 only (verified toolchain + minimal hello).

Scope Boundaries
Omit from the plan and acceptance criteria: pet domain, validation, pet-style APIs, persistence (localStorage, repositories, serialization, CRUD), application services, UI beyond a minimal hello path, and speculative "for later" modules.

Review Expectations
Keep the response plan-first and iterative. Do not expand into implementation tasks outside Phase 1.

Output Format Required
Return output using clear titled sections.
```

## Lesson 1 — Exercise 2: TDD project setup (smoke validation)

Append this section to the next prompt when running Lesson 1 Exercise 2:

```text
Smoke Validation Output Requirements
Return all of the following:
- file path used for the smoke test under `tests/`
- test output proving the runner works
- evidence that jsdom behavior is available (for example, `localStorage` checks)
- confirmation that the temporary smoke test was removed (or a clear note if you choose to keep it briefly)

Run:
npm test
```

## Lesson 1 — Pet model RED (Plan mode only)

Use with `/plan` and model **Auto** after Lesson 1 Exercise 2. Small planning pass; rely on loaded project skills. **RED only**—do not discuss later TDD phases.

```text
Business requirements
In plain language, specify the pet model slice: allowed species and statuses (full lists), default status for new pets, how new pets get identity (e.g. generated id, uniqueness), field rules (name, optional breed, age, optional status), validation as a list of human-readable errors with **every exact error string** tests will assert on, and what “serialize / round-trip” should mean for a created pet.

TDD — RED only
The next implementation step (outside Plan mode) will add the full Vitest suite plus **only** production **scaffolding** so the project compiles and tests **run**, with **every test failing**—no real behavior that makes assertions pass.

Test outline
State test file path and production module path (this lesson often uses `tests/models/pet.test.ts` and `src/models/pet.ts`), a short Vitest-oriented list of `describe` / `it` intents (constants, create, validate, serialization), and which symbols the tests will import from production (names only).
```

## Lesson 1 — Pet model RED (Agent — tests + scaffolding)

Use in **Agent** mode only after the **Lesson 1 — Pet model RED (Plan mode only)** checklist passes. Paste the approved plan into the thread if needed.

```text
Goal
Create the RED slice for the Pet model: full Vitest coverage in tests/models/pet.test.ts matching the approved plan, plus minimal src/models/pet.ts scaffolding so TypeScript and Vitest run.

Constraints
- Follow the business requirements and test outline from the approved plan exactly (including every agreed validation error string).
- Production code must be scaffolding only (types/signatures/throws/stubs)—no behavior that makes pet model tests pass.
- Retire the Phase 1 hello slice: remove temporary hello tests/source so unrelated tests do not pass during RED.

Verification
Run npm test. Report: zero passing tests for the pet model suite (assertion failures or scaffold throws are expected); confirm the suite runs.
```

## Lesson 1 — Pet model GREEN (Agent — satisfy tests)

Use in **Agent** mode only after Lesson 1 Pet model RED is honest (`npm test` runs with **zero passing tests** for the pet work; scaffolding may exist but must not satisfy behavior).

```text
Goal
Implement production code so **all** tests from your Lesson 1 Pet model RED plan pass (e.g. fill in `src/models/pet.ts` or the path your tests import).

Sources of truth (read both)
- Business requirements
In plain language, specify the pet model slice: allowed species and statuses (full lists), default status for new pets, how new pets get identity (e.g. generated id, uniqueness), field rules (name, optional breed, age, optional status), validation as a list of human-readable errors with **every exact error string** tests will assert on, and what “serialize / round-trip” should mean for a created pet.
- The failing test file (e.g. `tests/models/pet.test.ts`)

Constraints
- Smallest change that satisfies tests and the agreed error strings. Stay inside the pet model slice—no persistence, UI, or extra modules unless the plan already included them.

Verification
Run `npm test` and typecheck if defined. Report results.
```

## Lesson 1 — Test change policy (Plan mode, before further build)

Use with `/plan` and model **Auto** after you have done **one** Agent pass toward GREEN + REFACTOR in Lesson 1 Exercise 4. Append this block (or merge it as a titled section into `PLAN.md` / your working plan) **before** any further Agent implementation so the next build inherits the rule.

```text
Test change policy (developer gate)
Before any change to an existing test file (assertions, examples, `it` blocks, expected strings, or test data): execution pauses. The agent or implementer states in writing **why** the test should change (mismatched requirement, wrong agreed error string, duplicate coverage, etc.). **The developer must explicitly approve** that reason before test code is edited. Green is achieved by fixing production code or, after approval, by correcting tests to match the true spec—not by weakening tests without approval.
```

## Lesson 2 — PetStore RED (Plan mode only)

Use with `/plan` and model **Auto** in your `tdd-dayone` project after Lesson 2 Exercise 1 (Cursor rules) and when you are ready to add the persistence layer. **RED only** — do not describe GREEN implementation details.

```text
Business requirements
PetStore is a class that persists Lesson 1 `Pet` values in the browser using localStorage only. It must support:
- save(pet): store a pet; getById(pet.id) returns the same object shape (deep equality to the saved pet).
- save again with the same id overwrites the stored pet with the new fields.
- A new PetStore instance after saves must see the same persisted pets (shared storage).
- getById(id) returns undefined when no pet has that id.
- getAll() returns an empty array when nothing is saved; otherwise returns all saved pets (tests may allow any order if they use arrayContaining or equivalent).
- delete(id) returns true and removes the pet when it existed; returns false when the id did not exist; deleting one pet must not remove others.
- localStorage must use a single stable key `petstore_pets` holding a JSON array; after saving one pet, raw localStorage for that key parses to an array of length 1.

TDD — RED only
The next Agent step will add `tests/store/pet-store.test.ts` and `src/store/pet-store.ts` only as needed so the project compiles and `npm test` runs with every PetStore-related test failing. Production code must be scaffolding only (types/signatures/throws/stubs) — no behavior that makes PetStore tests pass. Lesson 1 Pet model tests must remain runnable.

Test outline
State paths `tests/store/pet-store.test.ts` and `src/store/pet-store.ts`. List `describe` / `it` intents for: save (retrieve by id, overwrite same id, persist across instances), getById (missing id), getAll (empty, multiple pets), delete (remove existing, false for missing, isolation when multiple pets), localStorage integration (key `petstore_pets`, parsed array length after one save). List imports by symbol name from `../../src/store/pet-store`, `../../src/models/pet` (e.g. PetStore, createPet, Pet) matching your layout.
```

## Lesson 2 — PetStore RED (Agent — tests + scaffolding)

Use in **Agent** mode only after the Lesson 2 PetStore RED plan checklist passes. Paste the approved plan into the thread if needed.

```text
Goal
Create the RED slice for PetStore: full Vitest coverage in tests/store/pet-store.test.ts matching the approved plan, plus minimal src/store/pet-store.ts scaffolding so TypeScript and Vitest run.

Constraints
- Follow the business requirements and test outline from the approved plan exactly (including localStorage key petstore_pets).
- Use createPet from Lesson 1 for test data; do not weaken Lesson 1 tests.
- Every new PetStore test must fail; Pet model tests may still pass.

Verification
Run npm test. Report: number of failing tests in PetStore suite, confirm zero PetStore tests pass, confirm Pet model tests still pass.
```

## Lesson 2 — PetStore GREEN (Agent — satisfy tests)

Use in **Agent** mode only after RED is honest: `npm test` runs with **zero passing tests** in the PetStore suite (every assertion fails or errors as expected for RED).

```text
Goal
Implement src/store/pet-store.ts so all tests in tests/store/pet-store.test.ts pass. Respect project rules: no-server (localStorage only, no fetch/XMLHttpRequest/axios), testing rule (describe/it, "should"), tdd-skill if .cursor/skills/tdd/SKILL.md exists.

Sources of truth
- The approved PetStore business requirements from your Plan pass
- The failing test file tests/store/pet-store.test.ts

Constraints
- Smallest change that satisfies tests. Keep STORAGE_KEY behavior consistent with tests (petstore_pets).
- Do not introduce network I/O.

Verification
Run npm test (and typecheck if defined). Report results.
```

## Lesson 3 — TDD skill (Plan mode only)

Use with `/plan` and model **Auto** in your `tdd-dayone` project before creating `.cursor/skills/tdd/SKILL.md`. This pass defines what the skill **must** contain so Lesson 2’s **`tdd-skill.mdc`** rule loads a real workflow instead of only WARNING.

```text
Skill purpose
Repo-local Cursor skill at .cursor/skills/tdd/SKILL.md — multi-step TDD workflow the agent reads end-to-end when work touches src/ or tests/. Must align with the rule path in tdd-skill.mdc.

YAML frontmatter (required)
- name: tdd
- description: One line stating test-driven development for this repo — red, green, refactor when src/ or tests/ change.

Body sections (required titles and intent)
1. When to invoke — triggers when implementing or changing features under src/ or when adding/updating/removing tests under tests/.
2. Workflow — state explicitly: follow this sequence exactly; do not skip steps. Subsections in order:
   - RED — Write failing tests first: mirror tests/ to src/ layout; happy path, edge cases, error cases; run npm test and confirm new tests FAIL; if tests pass before implementation they are wrong; if production code is removed, update tests in the same pass.
   - GREEN — Minimum implementation: only enough code to pass tests; no untested functionality; npm test ALL PASS.
   - REFACTOR — Clean up with tests green; no new features during refactor; npm test after every change.
   - VERIFY — Final npm test; tests follow testing rule (describe/it, "should"); spot-check naming vs PLAN.md; confirm no fetch/XMLHttpRequest/axios.
3. Stop conditions — all tests pass; no rule violations; implementation matches tests — nothing more, nothing less.

Out of scope for this skill file
- Do not embed PetService or domain specifics; keep the skill generic to the repo’s TDD policy.
```

## Lesson 3 — TDD skill (Agent — create SKILL.md)

Use in **Agent** mode only after the **Lesson 3 — TDD skill (Plan mode only)** checklist passes. Ensure `.cursor/skills/tdd/` exists (create directories if needed). Paste the approved plan into the thread if needed.

```text
Goal
Write .cursor/skills/tdd/SKILL.md to match the approved Lesson 3 skill plan (frontmatter + sections + stop conditions).

Constraints
- Output must be valid Markdown with YAML frontmatter as specified in the plan (name + description).
- Preserve the RED → GREEN → REFACTOR → VERIFY ordering and the “do not skip steps” rule.
- Do not shorten the workflow into vague bullets; keep actionable checklist language suitable for an agent to execute.

Verification
Confirm the file exists at .cursor/skills/tdd/SKILL.md and that tdd-skill.mdc’s skill gate path would resolve to it.
```

## Lesson 3 — PetService RED (Plan mode only)

Use with `/plan` and model **Auto** after `.cursor/skills/tdd/SKILL.md` exists (Exercise 1). **RED only** — do not specify GREEN implementation details beyond scaffolding contract.

```text
Business requirements
PetService is the business logic layer over Lesson 2 PetStore and Lesson 1 validation/createPet. It exposes:
- addPet(input: PetInput): returns a result object with success boolean; on success includes pet with generated id and fields; on failure includes errors array (strings from validatePetInput) and no pet. Valid pets must be persisted via PetStore so findPet returns them later.
- findPet(id): returns pet when present, undefined when missing.
- updatePet(id, input): on success returns updated pet (same id); on validation errors returns success false with errors; when id does not exist returns success false with errors array containing exactly the string "Pet not found" (verbatim); successful updates persist via PetStore; id must remain stable after update.
- removePet(id): returns true and removes pet when it existed; false when id did not exist.
- searchPets(optional query): with no query / undefined filter, returns all pets in the store. With species filter, only matching species. With name filter, case-insensitive partial match on pet name. With status filter, only matching status (pets default to intake per Lesson 1 — tests expect five intake and zero adopted when seeding defaults). Support combining filters (e.g. species + name). Return empty array when no matches.
- listPets(): returns all pets; empty store returns empty array.

Test data for search tests (required seeding in beforeEach or equivalent)
Before search assertions, ensure the store contains at least these five pets so filters are deterministic: Buddy (dog, breed Golden Retriever), Whiskers (cat, breed Siamese), Goldie (other), Bella (dog, breed Labrador), Tweety (bird). Ages as in curriculum (3,2,1,5,1) unless you adjust consistently in the plan and tests.

Types
- PetResult (or equivalent): { success, pet?, errors? }.
- PetSearchQuery (or equivalent): optional name string, optional species, optional status.

TDD — RED only
Next Agent step adds tests/services/pet-service.test.ts and src/services/pet-service.ts only as needed so the project compiles and npm test runs with every PetService test failing. Production is scaffolding only — no behavior that satisfies assertions. Lesson 1 and Lesson 2 tests must remain runnable and still pass.

Test outline
State paths tests/services/pet-service.test.ts and src/services/pet-service.ts. List describe/it intents for: addPet (valid + persisted, invalid errors), findPet (found, missing), updatePet (success, invalid input, not found with exact "Pet not found", id preserved), removePet (true removes, false missing), searchPets (all, by species, by name case-insensitive, by status intake/adopted counts with seeded data, combined filters, no matches), listPets (two pets, empty). List imports by symbol (PetService, PetInput, etc.) matching your layout.
```

## Lesson 3 — PetService RED (Agent — tests + scaffolding)

Use in **Agent** mode only after the Lesson 3 PetService RED plan checklist passes. Paste the approved plan if needed.

```text
Goal
Create RED slice: full tests/services/pet-service.test.ts per approved plan plus minimal src/services/pet-service.ts scaffolding so TypeScript and Vitest run.

Constraints
- Follow business requirements and test outline exactly (including verbatim "Pet not found" where specified).
- Use validatePetInput and createPet from Lesson 1; use PetStore from Lesson 2; clear localStorage in beforeEach where appropriate.
- Every PetService test must fail; Pet and PetStore suites must still pass.

Verification
Run npm test. Report failing PetService test count, zero PetService passes, confirm other suites still green.
```

## Lesson 3 — PetService GREEN (Agent — satisfy tests)

Use in **Agent** mode only after PetService RED is honest (zero passing tests in the PetService suite).

```text
Goal
Implement src/services/pet-service.ts so all tests in tests/services/pet-service.test.ts pass. Follow .cursor/skills/tdd/SKILL.md (now present). Respect rules: no-server, testing, tdd-skill, qodo-rules-get if applicable.

Sources of truth
- Approved PetService business requirements from your Plan pass
- The failing tests file tests/services/pet-service.test.ts

Constraints
- Smallest change that satisfies tests and agreed strings. No network I/O.
- Optional PetStore constructor injection is allowed if tests require it; otherwise default construction is fine if tests match.

Verification
Run npm test (and typecheck if defined). Report results.
```

## Lesson 4 — Hooks guardrails (Plan mode only)

Use with `/plan` and model **Auto** before creating `.cursor/hooks.json` in Lesson 4 Exercise 1. Keep this pass concise and plan-only.

```text
Goal
Produce an implementation plan that creates `.cursor/hooks.json` in the next Agent pass (do not create files in this Plan pass).

Required hooks
- Include exactly three `on_file_edit` hooks:
  1. Run tests when files in `src/**/*.ts` are edited.
  2. Run tests when files in `tests/**/*.ts` are edited.
  3. Block edits when files in `src/**/*.ts` contain server-call patterns (`fetch`, `XMLHttpRequest`, `axios`, or `http://`).
- Use reasonable blocking and timeout values for each hook.

OS command requirement
- If the current computer for this planning pass is Windows, produce PowerShell-compatible hook commands.
- Otherwise, produce bash-compatible hook commands.

Output required
Return titled sections: scope, acceptance criteria, rollback, and build handoff steps.
```

## Lesson 4 — Hooks guardrails (Agent — create hooks.json)

Use in **Agent** mode only after the **Lesson 4 — Hooks guardrails (Plan mode only)** checklist passes. Paste the approved plan into the thread if needed.

```text
Goal
Create `.cursor/hooks.json` from the approved Lesson 4 plan using the exact hook payload from plan output.

Constraints
- Implement only `.cursor/hooks.json` for this step (no unrelated lesson edits).
- Keep command text exactly as approved in plan output.
- Keep JSON valid and deterministic.

Verification
Run `npm test` and report results. Confirm `.cursor/hooks.json` exists and matches the approved payload exactly.
```

## Lesson 4 — PetUIService RED (Agent — tests + scaffolding)

Use in **Agent** mode directly (no plan pass) for Lesson 4 Exercise 2.

```text
Goal
Create a fresh RED slice for `PetUIService` by writing `tests/ui/pet-ui-service.test.ts` and only the minimum production scaffolding needed for TypeScript + Vitest to run.

Scope
`PetUIService` is the presentation layer over `PetService`. Cover formatting, filtering, sorting, and aggregate stats.

Required test coverage
- `formatPetCard`: includes name, capitalized species/status, age label grammar (`1 year` vs `N years`), and optional breed rendering.
- `filterBySpecies`: returns matching species only; returns empty array when none exist.
- `sortPets`: sort by `name`, `age`, and `species` with asc/desc behavior where applicable.
- `getPetStats`: total count, counts by species, counts by status, average age, and empty-store behavior.

Test data seed (beforeEach)
Seed at least these pets through `PetService`:
- Buddy (dog, Golden Retriever, age 3)
- Whiskers (cat, Siamese, age 7)
- Goldie (other, age 1)
- Bella (dog, Labrador, age 5)
- Tweety (bird, age 2, adopted)

RED constraints
- Tests should be complete and intentional, but `PetUIService` production code must remain scaffolding-only in this pass.
- Do not implement behavior that makes new `PetUIService` assertions pass.
- Keep prior Lesson 1-3 suites runnable.

Verification
Run `npm test` and report:
- `PetUIService` suite runs and fails (expected RED state)
- earlier suites remain green
```

## Lesson 4 — PetUIService GREEN (Agent — satisfy tests + refactor)

Use in **Agent** mode directly (no plan pass) for Lesson 4 Exercise 3.

```text
Goal
Implement `src/ui/pet-ui-service.ts` so all `tests/ui/pet-ui-service.test.ts` assertions pass, then perform a small refactor while keeping tests green.

Required behavior
- `formatPetCard(pet)`: format display text with name, capitalized species, optional breed, age label grammar (`1 year old` vs `N years old`), and capitalized status.
- `filterBySpecies(species)`: return only pets matching the given species.
- `sortPets(field, direction)`: support sorting by `name`, `age`, and `species` in ascending/descending order.
- `getPetStats()`: return total pets, counts by species, counts by status, average age, and safe empty-store defaults.

Architecture constraints
- `PetUIService` depends on `PetService` and remains presentation-layer only.
- Do not introduce network I/O (`fetch`, `XMLHttpRequest`, `axios`, or raw `http://` usage).
- Keep implementation aligned with prior lesson models/types and existing rules/hooks.

Refactor constraints
- Refactor only for clarity/readability after GREEN.
- No behavior drift; no new features beyond the existing test contract.

Verification
Run `npm test` and report:
- `PetUIService` suite passes
- all four lesson suites pass
```
