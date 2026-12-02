---
name: spex-spec
description: Create new specs or extend/change existing ones by interviewing the user. Use when the user wants to extend/change existing specs or create new ones — from a PRD, an RFD, a feature idea, a business rule, or a technical capability the product needs.
---

# Create, extend or change Specs

A spec describes _a capability the system must provide_: one coherent product behavior, or a technical implementation needed to support the product's rules, with its specifics captured as verifiable acceptance criteria. Each is written in line with the PRD: most break down its main capabilities, some capture supporting technical capabilities. A single source usually covers several capabilities, so it can produce one or more specs. Your job is to turn a fuzzy idea or PRD into schema-valid specs by asking the user focused questions, then writing one file per capability — or, when the user names an existing spec, to update/extend it in place.

## Paths

Replace `<spex-dir>` with the spex directory, printed by `spex info | spex jq -r .spex_dir`, and `<spec-id>` with the spec's `id`.

The schema at `<spex-dir>/schemas/spec.schema.json` is authoritative for field rules and contains worked examples. Read it before drafting.

For new specs write the result into `<spex-dir>/specs/<spec-id>.yaml`.

## Spec vs Rule

A specific capability the system must provide (an endpoint, integration, health check, performance target) -> spec. A cross-cutting rule all code must obey, enforceable package-wide -> rule.

## Scope rule: one capability per spec

A spec captures exactly one coherent capability; its specifics are the acceptance criteria. A PRD typically breaks down into many specs, so a single source can yield several. When the source covers more than one capability, identify each distinct one, propose the split as a list of specs (one `id` and one-line summary each), and confirm it with the user before drafting. Write each confirmed capability as its own spec file.

## Step 0 — Establish create vs edit

First decide whether this is a new spec or a change to one that already exists:

- If the user names an existing spec ID (for example `place-pizza-order`) or asks to update, extend, fix, or change a spec, this is an **edit**. Read `<spex-dir>/specs/<spec-id>.yaml` in full before doing anything else — this is the file you will modify, not replace. Read the PRD in full, at the path `spex info` prints as `prd`, so the change stays in line with the product's goal and capabilities. Confirm with the user what should change (new or revised acceptance criteria, a `packages` change, a status change), applying the same field rules as Step 3. Skip straight to Step 4, editing the existing file in place rather than writing a new one; preserve every untouched field.
- Otherwise, this is a **new spec** — continue with Step 1.

## Step 1 — Gather context first

Determine what the specs are based on before doing anything else:

- If the user attached or pasted a source (a PRD, an RFD, or a feature description) — whether as text or as a file path/link — treat it as the primary input. Read the attached file or the pasted text in full and pre-fill every answer you can from it before asking anything.
- If the user provided no source and nothing to spec, ask first what they want to spec. Do not invent a capability or proceed on assumptions.
- Read `<spex-dir>/spex.yaml` for the project overview. Package names are arbitrary, so read each package's `description` to learn its role and use that to determine the spec's `packages`.
- Read the PRD in full, at the path `spex info` prints as `prd`, to align the specs with the product's goal and capabilities.
- Run `spex specs --fields id title description --output <tmp-path>`, then read `<tmp-path>` for related specs, and read each related spec in full with `spex specs --id <spec-id-a> <spec-id-b>`. In a project with many specs, narrow the catalog with `--search <keyword>...`.
- Read the interface contracts in the spex directory's `contracts/` folder, listed per package under `contracts` in `spex.yaml`, to learn the existing interfaces the spec relates to.
- Run `spex rules --id writing-style --fields id path title description acceptance_criteria examples` for the writing conventions the spec's prose must follow.

## Step 2 — Identify the capabilities and clarify missing details

Break the source into distinct capabilities — one spec per capability (see the scope rule above). When there is more than one, confirm the split with the user before drafting.

Then look in the specs library for a template spec for each capability: run `spex lib specs --search <keyword>... --fields id description` with a few keywords and synonyms of the capability and pick the entry that matches it. When one matches, read it with `spex lib specs --id <id>` and use it as the starting draft for Step 3: keep its criteria with `is_done: false` on each, set `packages` to the project's packages, choose its `contract`, set `status` to `planned`, and adapt its wording to the project's terms. Tell the user which entry you started from, and that it is an opinionated default for the general case they can change for the project's needs. When no entry matches, write the spec from scratch.

Pre-fill every field you can from the source and existing context. Then invoke the `spex-grill-me` skill with the Skill tool to ask the user only about what's missing or ambiguous — unresolved details or acceptance criteria you cannot infer — putting each inferred answer to the user as your recommendation rather than assuming silently.

## Step 3 — Draft the fields

Draft each spec following the field rules in `<spex-dir>/schemas/spec.schema.json`, using its `examples` as the model for the YAML you write. Key points while drafting:

- `id` must convey the capability so it reads without opening the spec. It should be unique enough so that global search will find no other matches, prefer two or more words with dash as it's unlikely to match anything.
- Write `acceptance_criteria` as a list of `{id, must|must_not|should|should_not|may, data, is_done}` objects. Exactly one of `must`, `must_not`, `should`, `should_not`, `may` is present, naming the commitment level; its value is the verifiable statement. Add the optional `data` for details of the criterion, for example structured data with deep nesting. Order criteria MUST, MUST NOT, SHOULD, SHOULD NOT, MAY. These are the spec's specifics. `id` is a kebab-case slug unique within the spec that names the criterion's behavior, not its position (e.g. `auth-required`, not `ac-1`). It doubles as the criterion's short title, the only part of it that `spex coverage` reports and `spec:` annotations show, so make it read on its own. Every criterion you write — new spec or new criterion added to an existing one — gets `is_done: false`, since nothing is implemented yet; it keeps the criterion pending until its impl annotation exists and keeps the spec from being `active`, and `spex-test` clears it once `spex coverage` shows the criterion fully traced. Never set `is_done: false` on a criterion the user didn't ask you to add or change.
- Be specific. When the user has given a concrete decision — a constant, default, threshold, rate, or rule (e.g. each pizza takes one minute to make, two workers are on shift, the estimate is rounded to whole minutes) — capture it verbatim as its own verifiable criterion. Do not soften a value the user supplied into a vague directional statement, and do not invent a value the user did not supply: if a detail needed to make a criterion verifiable is missing, ask for it (see Step 2) instead of guessing.
- Describe end behavior, not implementation steps. A criterion must be verifiable from the outside — what the system does or exposes — not the internal steps taken to build it (installing a package, adding a dependency, creating a file, writing a migration).
- Leave out of the spec what belongs in the contract (drafted later by `spex-contract`), so each fact has one source. For an API spec, status codes, request and response properties with their types, and error shapes go in the OpenAPI contract, not in a criterion. State what the contract cannot express: when the behavior applies and the business rule behind it.
- Add the reason to a criterion whose why is not obvious from the statement (a business decision, a hidden constraint, a trade-off) as a trailing clause, e.g. `must: "round the delivery-time estimate up to whole minutes, so customers are never promised a time the kitchen cannot meet"`. Leave it out when the statement explains itself.
- Set `packages` to the packages that implement the capability, at least one, each matching a `package_short_name` in `spex.yaml`.
- When `packages` lists more than one package, make the division of responsibility explicit: every acceptance criterion must name the package that owns it at the start of its text, so the boundary between packages is unambiguous and no shared behavior is left unassigned. Split a behavior that crosses the boundary into separate per-package criteria rather than one vague criterion. For example, the API owns producing a value and the frontend owns presenting it — write must: "compute the delivery-time estimate in the `api` from the order's pizza count, the in-progress orders, and the workers on shift" and must: "display the estimate in the `frontend` in the cart and on the order confirmation" as distinct criteria.
- Set `blocked_by` only for specs that must be in place before this one can be implemented and their status is not `active`. Do not list a shared foundation that every capability rides on (e.g. the API surface), and never list an already-shipped or established spec. When nothing genuinely blocks the work, leave it absent.
- Set `contract` to the contract coverage the spec needs: `single` (the migration default) — a single `spec:contract <spec-id>` annotation for the whole spec, usual for a normal API spec; `for-each-ac` — a `spec:contract <spec-id>#<ac-id>` annotation per acceptance criterion, when each criterion exposes its own contract surface that must be individually traced; `none` — no contract coverage, when the spec has no interface contract at all. The field is required.
- Add a `coverage_ignore` entry `{layer: test, ac, reason}` after `contract` for an acceptance criterion that requires some behavior not to happen when no test can observe that absence in a meaningful way, so `spex-test` writes no placeholder test for it. For example, "must not check any downstream dependency when responding to `GET /health`": a test sees only the response, which a handler that does check would return too. Give a `reason` in one short clause saying why no meaningful test exists. Never add one for a criterion that merely takes effort to test or that the user didn't ask you to change; when unsure whether a test could prove it, ask the user.
- Write `description` as the spec's intent, not its summary: the goal it serves and the non-obvious decisions behind it, each with its reason, in 1–4 sentences. Focus on why, not on repeating `acceptance_criteria`, and leave the step-by-step implementation to the plan or the agent. When the capability explains itself, one sentence of purpose is enough.
- When the reason behind a decision is not in the source, the PRD or the user's answers, ask for it in Step 2 instead of guessing, and put your inferred reason to the user as a recommendation.
- Add `examples` only when a request/response, payload, or usage snippet clarifies the capability better than prose. Key each entry with a short label (e.g. `request`, `response`).

## Step 4 — Write, then offer edits

For each drafted or edited spec:

1. Write it to `<spex-dir>/specs/<spec-id>.yaml` — the filename must equal the `<spec-id>`. Use literal block scalars for multi-paragraph `description`. When editing an existing spec, change only what the user asked for and leave every other field, its ordering, and formatting untouched.
2. Check the `description`: compare it sentence by sentence with `acceptance_criteria` and drop or rewrite every sentence that only restates a criterion.
3. Validate the result against `<spex-dir>/schemas/spec.schema.json`.
4. Tell the user the path you wrote (or the diff you applied, for an edit) and ask whether they want to change anything further. Apply any requested edits in place.
5. When `packages` lists more than one package (for example `frontend` and `api`), name each in its acceptance criteria as shown in the example. For a single-package spec, omit the package name from acceptance criteria — it's already redundant with `packages`.

## Example

Written to `specs/reset-password.yaml`:

```yaml
id: reset-password
title: Let users reset a forgotten password
description: >-
  Lets a user who forgot their password get back into their account without
  contacting support. The link is short-lived and single-use, and the request
  never reveals whether an email is registered, because a reset flow is the
  easiest place to take over an account or learn who has one.
acceptance_criteria:
  - id: send-reset-link
    must: "send a reset link to the account's email in the `api` when the user requests a reset with a registered email"
    is_done: false
  - id: reset-link-expiry
    must: "expire the reset link in the `api` 30 minutes after it is sent"
    is_done: false
  - id: reset-link-single-use
    must: "invalidate the reset link in the `api` once it has been used"
    is_done: false
  - id: new-password-meets-rules
    must: "require the new password in the `api` to meet the account's standard password rules"
    is_done: false
  - id: no-email-enumeration
    must_not: "reveal in the `api` whether an email is registered when a reset is requested for an unknown email"
    is_done: false
  - id: request-reset-from-sign-in
    must: "let the user request a reset link in the `frontend` from the sign-in screen"
    is_done: false
  - id: choose-new-password-from-link
    must: "let the user choose a new password in the `frontend` from the reset link"
    is_done: false
  - id: sign-out-other-sessions
    should: "sign the user out of all other active sessions in the `api` once the password is reset"
    is_done: false
packages:
  - api
  - frontend
status: planned
contract: single
```

## Step 5 — Point to the next skill

After the specs are written, offer to draft each one's contract: run `spex-contract <spec-id>` with the spec's `id`.

Follow the `writing-style` rule read in Step 1.

---

# Project

Everything above `Project` is overridden on `spex update`, any project specific data should be added here
