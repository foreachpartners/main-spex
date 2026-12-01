---
name: spex-rule
description: Create a new rule, edit an existing one, or remove one by interviewing the user. Use when the user wants to create, extend, update, remove, or delete a rule — from a coding standard, a style guide, a security policy, an engineering decision, an existing code pattern, or a named existing spec.
---

# Create, Edit or Remove a Rule

A rule describes _how the code and artifacts are built_: one coherent cross-cutting convention or rule (style, structure, security, traceability, documentation), with its individual rules captured as acceptance criteria. It is not tied to one feature — it applies across whole packages. Your job is to turn a fuzzy convention into one schema-valid rule by asking the user focused questions, proposing automated checks that verify it, then writing the file — or, when the user names an existing rule, to update it in place.

## Paths

Replace `<spex-dir>` with the spex directory, printed by `spex info | spex jq -r .spex_dir`, and `<rule-id>` with the rule's `id`.

The schema at `<spex-dir>/schemas/rule.schema.json` is authoritative for field rules and contains worked examples. Read it before drafting.

Writes a schema-valid YAML file to `<spex-dir>/rules/**/<rule-id>.yaml`

## Spec vs Rule

A cross-cutting rule all code must obey, enforceable package-wide -> rule. A specific capability the system must provide (an endpoint, integration, health check, performance target) -> spec.

Rules are loaded into the agent's limited context whenever it works on an applicable package, so a rule must earn that cost: a convention that matters and is used often (`openapi-conventions`, needed on every endpoint) -> rule. A requirement implemented once and then forgotten (`password-policy`) -> spec.

## Scope: one convention per rule

A rule captures exactly one coherent cross-cutting convention; its individual rules are the acceptance criteria. If the user describes several unrelated conventions, propose splitting them into multiple rules and confirm the split before writing.

### Small conventions: use general-rules instead of a new file

Not every convention earns its own file. If the requested convention is small — a single terse acceptance criterion (for example "no console.log", "always run gofmt before commit") — and doesn't share a theme with any existing rule, don't create a dedicated rule for it. Instead propose adding it as one more acceptance criterion (with its check) to the catch-all bucket for the packages it applies to:

- `rules/general-rules.yaml` (`id: general-rules`) when it applies project-wide or to every package the user names.
- `rules/general-rules-<package-short-name>.yaml` (`id: general-rules-<package-short-name>`) when it applies to one specific package only.

If the matching bucket file already exists, treat this as an edit to it (see Step 0): read it in full and append the new acceptance criterion and check, preserving everything else untouched. If it doesn't exist yet, create it fresh with this single criterion — it will grow as more small, unrelated conventions come in.

A convention still gets its own dedicated file when it has multiple related acceptance criteria, a clear theme of its own, or the user asks for a separate file. Confirm which path you're taking with the user before writing.

## Step 0 — Establish create, edit or remove

First decide whether this is a new rule, a change to one that already exists, or the removal of one:

- If the user asks to remove, delete, or drop a rule, or to stop a package using it, this is a **removal**. Skip the steps below and follow "Remove a rule" at the end.
- If the user names an existing rule ID (for example `secret-handling`) or asks to update, amend, fix, or change a rule, this is an **edit**. Read `<spex-dir>/rules/<rule-id>.yaml` in full before doing anything else — this is the file you will modify, not replace. Also read its checks and any `script` bodies at `<spex-dir>/rules/<rule-id>/`. Confirm with the user what should change (revised or new acceptance criteria, new or adjusted checks, a scope change), applying the same field rules as Steps 3–4. Skip straight to Step 5, editing the existing file (and any check scripts) in place rather than starting over; preserve every untouched field, its ordering, and formatting.
- Otherwise, this is a **new rule** — continue with Step 0's source-gathering below, then Steps 1–4.

### Establish the source (new rules only)

Determine what the rule is based on before doing anything else:

- If the user attached or pasted a source (a style guide, a security policy, an engineering decision, or a code excerpt) — whether as text or as a file path/link — treat it as the primary input. Read the attached file or the pasted text in full and pre-fill every answer you can from it before asking anything.
- If the user provided no source and no convention to write down, ask first what convention they want to turn into a rule. Do not invent a convention or proceed on assumptions.

## Step 1 — Gather context first

Before asking the user anything, read what already exists so you don't ask for known answers or create duplicates:

- Read `<spex-dir>/spex.yaml` for the project overview, the packages, and which rules they already list. Package names are arbitrary, so read each package's `description` to learn its role.
- Read `<spex-dir>/rules/**/*.yaml` for related rules and to match their style. Reuse an existing rule rather than duplicating its convention. Note whether `general-rules.yaml` or a per-package `general-rules-<package-short-name>.yaml` already exists — see "Small conventions".
- Look in the rules library for a rule on the convention: run `spex lib rules --search <keyword>... --fields id description` with a few keywords and synonyms of it. When an entry matches, read it with `spex lib rules --id <id>` and offer the user to take it as it is, or to use it as the starting draft of their own rule. To take it as it is, run `spex lib rules --id <id> --copy <spex-dir>/rules`, add its `id` under `rules` in `spex.yaml` for each package the user names, run `spex check` and stop here. Otherwise tell the user which entry you started from and continue.

## Step 2 — Clarify missing details with the user

Pre-fill every field you can from the source and existing context. Then ask the user only about what's missing or ambiguous — the rationale (what the convention protects against), the acceptance criteria, and which packages it applies to. Confirm anything you inferred rather than assuming silently.

## Step 3 — Draft the fields

Follow the field rules in `<spex-dir>/schemas/rule.schema.json` and use its `examples` as the model for the YAML you write. Key points while drafting:

- `id` must convey the convention so it reads without opening the rule. It should be unique enough so that global search will find no other matches, prefer two or more words with dash as it's unlikely to match anything.
- Write `description` as the rule's intent, not its summary: what it protects against and the non-obvious decisions behind it, each with its reason, in 1–4 sentences. Focus on why, not on repeating `acceptance_criteria`. When the rule explains itself, one sentence of purpose is enough.
- Write `acceptance_criteria` as verifiable statements, each beginning with a commitment level, ordered MUST, MUST NOT, SHOULD, SHOULD NOT, MAY. A rule is a global rule that always applies, so its criteria carry no implementation checkbox.
- Keep each criterion provable by an automated check or by AI inspection.
- Add the reason to a criterion whose why is not obvious from the statement (a common mistake, hidden platform behavior, a trade-off) as a trailing clause, e.g. `MUST use UUID v7 for sortable keys, so inserts append to the end of the key index`. Leave it out when the statement explains itself.
- Prefer a book as the example domain in `examples` (`BookId`, `Book`, `BookView`) unless the rule targets another domain, so examples read the same across rules.

## Step 4 — Propose checks

For each acceptance criterion, propose how it can be verified automatically, then confirm the set with the user before writing. Pick the simplest check `type` that proves the criterion:

- `regexp` — match file contents. Use `negate: false` (default) when a match is a violation (forbidden pattern); use `negate: true` when a file with no match is a violation (required pattern). Narrow with `include`/`exclude` globs.
- `glob` — match file paths. Use it to forbid or require the presence of files (for example `**/*.bak`).
- `ast-grep` — match a code structure by syntax tree, ignoring comments/strings, tolerating reformatting, and expressing relational constraints (a node inside or not inside another, argument text matching a sub-pattern) that `regexp` cannot. Give it a structural `pattern` (e.g. `console.log($$$ARGS)`; `$VAR` binds one node, `$$$VAR` a list) or a full ast-grep `rule` object (`pattern`, `kind`, `regex`, `inside`, `has`, `not`, `all`, `any`, with metavariable `constraints`), mutually exclusive. Set `language` (e.g. `typescript`, `rust`) or omit it to infer per file from the extension, skipping files with no matching language. Use `negate: false` (default) when a match is a violation, `negate: true` when a file with no match is a violation.
- `script` — run an external script named by `script:` (a bare filename, resolved in the rule's script folder `rules/<rule-id>/<script>`, beside the rule file). Use it when a rule needs logic a regex can't express. Set `run: per-file` (default) to invoke it with the matched files as arguments. Set `run: per-package` to invoke it once per package, in that package's directory, with no arguments. Set `run: project` to invoke it exactly once, with no arguments.

Guidance:

- Name each check in kebab-case, unique within the rule. A `script` check names its program with `script:` (just the filename), resolved in the rule's script folder `rules/<rule-id>/` so checks from different rules never share a path.
- Set `severity: warn` for advisory checks and `error` (default) for enforced ones.
- Not every criterion needs a check. When a criterion can only be judged by AI or human review, say so and leave it without a check rather than inventing a brittle one.
- When you propose a `script` check, also draft the file it references: a POSIX `sh` script that exits non-zero on violation. Store it at `rules/<rule-id>/<check-name>.sh` and mirror the header style of existing scripts (`# <rule-id> / <name>`). A `per-file` script receives the candidate files as arguments; a `per-package` script receives none.
- A failing script MUST emit one finding per line on stdout following the script location contract: `<location><TAB><message>`, where `<location>` is a package-relative file (optionally `<file>:<line>`) and `<message>` describes the violation. This gives script errors the same per-file precision as `regexp` and `glob` checks, so a `check_ignore` baseline can suppress them per file. Emit a file-less finding (no location, leaving the part before the tab empty, or printing a line with no tab) only when the violation has no natural path, for example a rule about git history. Do not print a multi-line dump for one violation — emit one tab-separated line per location:
  ```sh
  printf '%s:%s\t%s\n' "$file" "$lineno" "matches forbidden pattern"
  ```
- A script receives the absolute path of the spex directory in the `SPEX_DIR` environment variable. When it needs data from `spex.yaml` (the project name, the package list), read it with `spex jq` rather than parsing `spex.yaml` by hand — hand-parsing is brittle and duplicated across scripts, and `jq` itself may not be installed. `spex jq` runs a jq filter on JSON or YAML (e.g. `spex jq -r .project_name "$SPEX_DIR/spex.yaml"`); pipe `spex info` into it for the fully-resolved configuration, with absolute package paths (e.g. `spex info | spex jq -r '.packages[].path'`).

Draft the checks (and any script bodies) into the rule; you write them and offer edits in Step 5.

## Step 5 — Write, then offer edits

1. Write the rule to `<spex-dir>/rules/<rule-id>.yaml` — the filename must equal the `<rule-id>` (`general-rules.yaml` or `general-rules-<package-short-name>.yaml` when folding into the catch-all bucket). Use a literal block scalar (`>-`) for a multi-paragraph `description`. When editing an existing rule — including appending to an existing general-rules bucket — change only what the user asked for and leave every other field, its ordering, and formatting untouched. Exception: when the rule sets `sync_with_upstream: true` it came from the rules library, so change it to `false`, otherwise `spex update` overwrites the edit, and its scripts, with the bundled version. Leave `sync_with_upstream` alone when it is `false` or unset, and never add it to a new rule.
2. Write any `script` check bodies to the path referenced by `script:` (`<spex-dir>/rules/<rule-id>/<name>.sh`) and make them executable.
3. For a new rule (including a newly created general-rules bucket), add its `id` under `rules` in `spex.yaml` for each package the user said it applies to.
4. Run `spex check` to validate compliance.
5. Tell the user the rule and checks you wrote (or the diff you applied, for an edit) and where. Say when you set `sync_with_upstream: false`: the rule no longer receives upstream updates. Then ask whether they want to change anything further. Apply any requested edits in place.

## Example

A themed, multi-criterion convention earns its own file — written to `rules/writing-style.yaml`:

```yaml
id: writing-style
title: Writing style
description: >-
  Specs, code, and docs are read by engineers and AI agents alike. Direct,
  imperative prose with explicit commitment levels keeps rules unambiguous.
acceptance_criteria:
  - "MUST use imperative, directive language: 'Load config at startup.' not 'We'll load config...'"
  - "MUST use RFC 2119 commitment levels — MUST, SHOULD, MAY, MUST NOT, SHOULD NOT"
  - "MUST NOT use motivational or hedging phrases ('Great job!', 'maybe', 'I think')"
checks:
  - name: no-hedging-language
    description: Flag hedging and motivational phrasing
    type: regexp
    pattern: "(?i)\\b(maybe|perhaps|great job)\\b"
    severity: warn
```

A small, single-criterion convention with no theme of its own joins the shared bucket instead — appended as one more entry in `rules/general-rules.yaml`:

```yaml
id: general-rules
title: General rules
description: >-
  Miscellaneous cross-cutting conventions too small to warrant their own rule.
acceptance_criteria:
  - "MUST NOT use `console.log` in application code — use the project logger"
checks:
  - name: no-console-log
    description: Stray console.log calls should use the project logger instead
    type: regexp
    pattern: "console\\.log\\("
    include:
      - "**/*.ts"
      - "**/*.tsx"
    exclude:
      - "**/*.test.ts"
    severity: error
```

## Remove a rule

1. Read `<spex-dir>/spex.yaml` and list the packages that list the rule's `id` under `rules`. Confirm with the user which packages stop using it; when the user asks to remove the rule altogether, that is every package listing it.
2. Remove the `id` from `rules` of each confirmed package in `spex.yaml`, leaving everything else untouched.
3. If no package lists the `id` under `rules` any more, delete `<spex-dir>/rules/<rule-id>.yaml` and its script folder `<spex-dir>/rules/<rule-id>/`, if there is one. A rule from the rules library stays available there, and `spex update` never brings it back.
4. If another package still lists the `id`, keep the rule's files.
5. Run `spex check`. Fix a stale `check_ignore` entry or other reference to the removed rule that it reports.
6. Tell the user which packages stopped using the rule and whether its files were deleted.

Follow the project's writing style: imperative and directive, clarity over brevity, brevity over all else. No filler, hedging, motivational, or apologetic phrasing.

---

# Project

Everything above `Project` is overridden on `spex update`, any project specific data should be added here
