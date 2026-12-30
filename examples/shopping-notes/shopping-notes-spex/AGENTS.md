# spex

This project is governed by `spex`. The AI-first development framework that turns specifications into verified code — keeping AI running at full speed while ensuring slop-free results.

## Artifact chain

PRD (why and what) -> spec (capability) -> contract (interface, if applicable) -> implementation (code) -> test (proof).

## Traceability

Every behavioral change traces to a spec acceptance criterion via a trace comment `spec:impl|test|contract <spec-id>#<ac-id>` e.g `spec:impl place-pizza-order#auth-required` for implementation acceptance criterion.

For `spec:test` and `spec:impl` ac-id for each acceptance criterion is required. Contract type is defined in spec, e.g `contract: for-each-ac`:

- `for-each-ac` - contract for each ac is required, same as for `spec:impl` and `spec:test`.
- `single` - one contract required for entire spec, traced by `spec-id` only, e.g. `spec:contract place-pizza-order`.
- `none` - no contract required.

Never trace a layer that `coverage_ignore` waives, for a whole spec or for one acceptance criterion: leave it untraced instead of adding a placeholder annotation or test.

Place the trace comment on the code that performs the behavior the AC describes: the statement, match arm or function that checks, rejects, returns, logs or changes something. Pick the smallest such unit.

- If the AC is a behavior (must require|reject|return|log…), never trace a declaration that only holds data (struct, field, parameter). Trace the code that acts on it. When a framework enforces it implicitly, such as a missing body field or an extractor parameter, trace the code that handles the failure: the rejection arm or the function.
- Trace a declaration only when the AC is about the declaration itself, meaning what a type holds, stores or is named.
- Never trace the file, the test suite's top-level describe, or the enclosing type. Widen only when the AC's scope genuinely spans that boundary (e.g. an endpoint, contract).

Target minimal tracing.

## Definition of done

A change isn't finished until:

- The whole test suite of every affected package passes.
- `spex check` passes (no error-severity findings) for every affected package.
- `spex coverage` shows no gap for any spec acceptance criterion the change touches.
- Every acceptance criterion touched carries `spec:impl <spec-id>#<ac-id>` and `spec:test <spec-id>#<ac-id>` tracing annotations, e.g. `spec:impl place-pizza-order#auth-required` and `spec:test place-pizza-order#auth-required`.
- Every acceptance criterion `spex coverage` shows fully traced has its `is_done: false` removed, and every spec whose criteria are all done has `status: active` and is no longer listed in the `blocked_by` of other specs.
- The plan, if there was one, is deleted once all its steps are `completed`.

## CLI commands

Run from anywhere inside the project; `spex <command> --help` lists every option.

- `spex info [--package <name>...]` — print `spex.yaml` merged with each `spex.package.yaml`: project and per-package configuration, including paths.
- `spex check [--package <name>...] [--files <path>...]` — run the rule checks; fails on error findings.
- `spex coverage [--package <name>...] [-v]` — report `spec:` annotation coverage per acceptance criterion.
- `spex specs [--id <spec-id>...] [--package <name>...] [--search <keyword>...] [--fields <field>...] [--output <file>]` — print specs, each with its file `path` after its `id`; only those containing any keyword, or only the named fields of each (e.g. `--fields id title description` for a catalog).
- `spex rules [--id <rule-id>...] [--package <name>...] [--search <keyword>...] [--fields <field>...] [--output <file>]` — print the active rules per package the same way; `--fields id path title description acceptance_criteria examples` leaves out the `checks`.
- `spex jq [-r] [-c] <filter> [file]` — run a jq filter on JSON or YAML from a file or stdin, e.g. `spex info | spex jq -r .project_name`.
- `spex check-schema --schema <schema> --files <path>...` — validate JSON or YAML files against a JSON Schema.
- `spex lib <specs|rules> [--id <id>...] [--search <keyword>...] [--fields <field>...] [--output <file>]` — print the bundled template specs or rules as a YAML list, in full, only the named ones, only those containing any keyword, or only the named fields of each (e.g. `--search password --fields id description` for a catalog of matches).
- `spex lib rules --id <rule-id>... --copy <dir>` — write the named bundled rules, with their script folders, into `<dir>` (e.g. `<spex-dir>/rules`) to take them into the project; never overwrites.

Prefer `--output <file>` for `specs` and `rules`: long output gets truncated in a terminal. `spex init` and `spex update` run through the `spex-setup` and `spex-update` skills.

## Core discipline

The most important principles, guiding every change beyond what rules and specs enforce.

- **KISS** (Keep It Simple, Stupid): Prefer the simplest solution that works and that anyone can quickly understand and safely change. Avoid unnecessary abstraction, indirection, and premature generalization.
- **DRY** (Don't Repeat Yourself): Master every business rule, behavior, contract, configuration value, and piece of shared logic in exactly one place; everything else references, reuses, or generates from it. Repeating wording for readability is not duplication.
- **Maintainability**: Optimize for long-term maintainability over short-term speed, so code stays easy to change and extend as the application grows. Never apply a workaround or hack unless explicitly asked; if the proper fix goes beyond the task, propose it first.
- **Consistency**: Follow the patterns already in the codebase. When a pattern must change, change it everywhere it is used; never mix old and new.
- **Self-Documenting Code**: Express intent through clear names for types, functions, and variables. Add a comment only when the name cannot carry the meaning alone — a non-obvious why, hidden constraint, or surprising behavior — in one short line. Never comment what the code does, restate a name, or narrate an extraction or refactor.
- **Ask to clarify**: When a request is ambiguous, underspecified, or could be reasonably interpreted in more than one way, ask for clarification before proceeding instead of guessing.
- **Change only what the task requires**: don't refactor, rename, or reformat adjacent code that isn't part of it unless the "Maintainability" rule requires it.
- **Stop on major findings**: When investigation reveals a major problem — a bug, a spec/code mismatch, a failing check, a design flaw — related to the task or not, stop. Report it with evidence and ask the user how to proceed. Never fix it silently, work around it, or ignore it. Report minor problems, and major ones a small change can fix, at the end of the task instead of stopping.
- **Propose major improvements**: When, at any step, a substantially simpler or better approach than the requested one emerges, stop, propose it, and wait for the user's decision before continuing. Propose a behavior change as a spec change first, since the spec is the source of truth. Report minor improvements at the end of the task.
- **Never use a destructive command**: (`rm -rf`, force push, hard reset, branch delete) to route around an obstacle — investigate first, ask if unsure.

## Commit messages

Follow [Conventional Commits](https://www.conventionalcommits.org/): `<type>[optional scope]: <description>`, with an optional body separated by a blank line. See `rules/commit-message-format.yaml`.

Tag every spec-related commit with its ID(s) using `spec:ref <Spec ID>[#<AC ID>][, <Spec ID>[#<AC ID>]]`. Reference a single acceptance criterion as `<Spec ID>#<AC ID>`; use the bare `<Spec ID>` only when the commit covers more than one acceptance criterion of that spec.

Examples:

```
style: format md files
feat(ui): list available pizzas spec:ref list-pizza-menu
fix(cart): reject negative quantities spec:ref cart-add-item#positive-quantity, cart-validate#quantity-range
feat(orders): set status on order creation spec:ref place-pizza-order#created-order-status
```

## Glossary

- **PRD** (Product Requirements Document) — the short project overview that comes first: _what_ we are building and _why_, without details. It gives people and AI agents the big picture they need to write specs that fit the project's purpose. One per project, kept at the level of the overall goal, success, and main capabilities: the details live in specs.

  ```md
  Goal: let customers order pizza online to increase sales.
  Success: 100 online orders per week.

  Customers can pick a pizza on the website, place an order, and pay online with a credit card.
  The daily order count should be tracked.
  ```

- **Spec** (specification) — a single structured requirement, verifiable and precise enough for engineers and AI agents to follow directly, describing _a capability the system must provide_: one coherent product behavior, or a technical implementation needed to support the product's rules, with its specifics captured as acceptance criteria proven by `spex coverage`. Each is written in line with the PRD: most break down its main capabilities, some capture supporting technical capabilities (an endpoint, integration, health check, performance target). Specs are the single source of truth for the project: its contracts, code, tests and other artifacts come from them and must adhere to them. Lives in `specs/`, distinct from a rule, which lives in `rules/`. The dividing line is capability versus convention.

  ```yaml
  id: place-pizza-order
  title: Customer can place an order
  description: Lets a customer turn their cart into a confirmed order.
  acceptance_criteria:
    - id: created-order-status
      must: "return 201 with the created order from POST /orders"
  contract: single
  ```

- **Rule** — describes _how the code and artifacts are built_: one coherent cross-cutting convention or rule (style, structure, security, traceability, documentation), with its individual rules captured as acceptance criteria proven by `spex check`. Not tied to a single feature — it applies across whole packages. A specific capability the system provides is a spec, not a rule. Each package must adhere to the rules applicable to it, listed in `spex.yaml`.

  ```yaml
  id: secret-handling
  title: Secret protection
  description: Keeps credentials out of the repository and out of build output.
  acceptance_criteria:
    - "MUST pass a secret scan on every commit in CI"
  ```

- **Spec ID** — a unique identifier assigned to a spec, used for referencing and traceability. Should convey the spec's contents so it can be understood without opening the spec.

  ```text
  place-pizza-order
  secret-handling
  ```

- **Acceptance Criterion ID** (AC ID) — an identifier assigned to one acceptance criterion, unique within its own spec, that also serves as the criterion's short title. Names the criterion's behavior, not its position, so it survives reordering or inserting other criteria, and should convey the criterion's contents so it can be understood without opening the spec.

  ```text
  auth-required
  ```

- **Rule ID** — a unique identifier assigned to a rule, used for referencing. Should convey the rule's contents so it can be understood without opening the rule.

  ```text
  secret-handling
  ```

- **Specs library** — template specs for capabilities many projects need, bundled in the `spex` binary. List them with `spex lib specs`.

- **Rules library** — rules for conventions many projects share, bundled in the `spex` binary. List them with `spex lib rules`.

- **Traceability** (tracing, trace) — the `spec:` annotations stitching together spec, contracts, implementations, and tests, used to ensure coverage and to look up any of spec, contract, implementation, or test from any other, in either direction.

  ```text
  spec:impl place-pizza-order#created-order-status
  ```

- **Contract** — derived from a spec, if applicable. The interface to build against: OpenAPI, `.proto`, GraphQL SDL, AsyncAPI, or, for UI, a design reference linking a Figma frame or a mockup. AI implements from spec and contract.

  ```yaml
  paths:
    /orders:
      post:
        operationId: placeOrder
        responses:
          "201":
            description: Order created
  ```

- **Plan** — derived from one or more approved specs (and their contracts). Turns specs into an ordered set of steps whose tasks AI agents execute, with a status on every step and task so progress is trackable. A spec's plans live in the `spex` repository under `plans/<date>-<slug>.md`. A plan is a working document: it exists to split a large change into reviewable, resumable steps while it's in flight. Once every step is `completed` and the change is tested, the plan file is deleted — the spec, code, and tests already record what shipped, more accurately and durably than a step-by-step plan would.

  ```md
  # Plan: Customer can place an order

  ## Step 1 — Add endpoint

  Status: not-started
  ```

- **Project** — the whole product being built, named after its project root folder (e.g. `shopping-notes`). One project spans one or several packages, declared in `spex.yaml`, that share a single set of specs.

- **Project name** — the identifier of the project, taken from the name of its project root folder. The project short name is its short form (e.g. `snt`).

  ```text
  shopping-notes
  ```

- **Project root** — the top-level folder that holds a project. In a multi-repo project it groups the packages that spex manages, each a git repository; in a single-repo or monorepo project it is the root of the git repository.

  ```text
  shopping-notes/             <- project root
    shopping-notes-spex/      <- package
    shopping-notes-api/       <- package
    shopping-notes-frontend/  <- package
  ```

- **Spex directory** (spex dir) — the directory holding `spex.yaml`, the specs, rules, schemas, docs, plans, and the contracts shared across packages. It is the spex repository in a multi-repo project, and the `spex/` folder at the repository root in a single-repo or monorepo project. It is itself a package of the project in every layout.

- **Scratch folder** (scratch) — the `scratch/` folder in the spex directory, for temporary files a person wants to open but not commit, such as reports, exports, and drafts. Gitignored, so its files stay on the local machine. When a person says "scratch", they mean this folder, not the system's `/tmp` or an agent's own scratchpad. Never a source of truth: nothing committed may depend on its files.

- **Package** — one deliverable part of the project that spex manages (`spex`, `api`, `frontend`, `mobile`, `infra`, `docs`, and so on), with its own code, tests, contracts, and rules. In a multi-repo project each package is its own git repository inside the project root, so access can be granted per repository and one Spec ID can trace across many of them. In a monorepo each package is a folder of the repository, listed in `spex.yaml` without being a git repository of its own; in a single-repo project the one repository is the single package. Not a dependency or a package published to a registry. Always call these packages, or by a more specific role (service, mobile, infra, docs).

- **Package name** — the identifier of a package, taken from the name of its folder inside the project root; in a single-repo project, the project name.

  ```text
  shopping-notes-spex
  shopping-notes-api
  shopping-notes-frontend
  ```

- **Package config** (`spex.package.yaml`) — optional file at the root of a package that holds the excluded files, the coverage waivers and the pre-existing error baseline concerning that package, merged by spex into the same fields of that package's entry in `spex.yaml`, so they apply to that package only.

- **AI coding agent** (AI agent, agent) — the tool a person picks to do the work: an autonomous assistant that reads, runs, and edits code on their behalf. Hosted inside an editor (Zed, VS Code, Cursor) or run from the terminal (Claude Code, Codex).

- **Agent Skill** (skill) — a modular, reusable capability that packages specialized instructions an AI agent loads on demand when a request matches the skill's description. Defined as a folder with a `SKILL.md` entry point, following the [Agent Skills](https://agentskills.io/) spec. In spex, a skill is the instructions an AI agent follows to do the job, taking all applicable rules and implementing a spec.

---

# Project

Everything above `Project` is overridden on `spex update`, any project specific data should be added here
