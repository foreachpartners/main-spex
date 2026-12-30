---
name: spex-implement
description: Carry out an existing plan, or implement an ad-hoc user request. Use when the user wants to carry out a plan from <spex-dir>/plans/<plan-name>, or asks for a change without a formal plan.
---

# Process

**You MUST follow each process step without skipping**, no matter whether you are implementing an existing plan or an ad-hoc user request.

## Step 1 — Gather context

**Do not edit or write any code files until this step is done; do not skip it**.

### With a plan

Read the plan. Run `spex specs --id <spec-id-a> <spec-id-b>` for the plan's `Specs` to read the governing specs.

### Without a plan (ad-hoc user request)

1. Determine packages we will work on (e.g. frontend, backend).
2. Run `spex rules --package <package-a> <package-b> --fields id path title description acceptance_criteria examples --output <tmp-path>` for the affected packages from step 1, then read `<tmp-path>` for the governing rules.
3. Determine all governing spec IDs related to the request.
4. Run `spex specs --id <spec-id-a> <spec-id-b>` for the spec IDs from step 3 to read the governing specs.
5. Produce a note in response with a list of governing rules and specs.

### Both paths

Read all specs from step 1 and the governing rules from `<tmp-path>`. Don't skip anything, this is not negotiable!

## Step 2 — Implement

### With a plan

Its steps are already ordered — skip any step or task already `completed` and resume at the first incomplete one.

Edit the `Status` in place as you go. Use only `not-started`, `in-progress` and `completed`. Leave every other line of the plan untouched.

### Without a plan (ad-hoc user request)

Split the request into tasks only when it spans independent packages or clearly separable files; most requests are a single task.

### Both paths

Within a unit, run every task in parallel, one AI agent per task.

If a task fails or an agent cannot complete it, stop, report what failed, and ask the user how to proceed rather than pressing on with dependent work.

This step implements the change and updates the existing tests it makes outdated — it does not add new tests. Use `spex-test` for that once implementation is done.

As you implement each acceptance criterion, annotate its boundary with `spec:impl <spec-id>#<ac-id>` (or, for a contract, an OpenAPI `x-*` vendor extension whose value is `spec:contract <spec-id>` — anchored per criterion as `spec:contract <spec-id>#<ac-id>` when the spec's `contract` is `for-each-ac`), tagging the specific criterion id it satisfies. `spex coverage` traces active and in-progress specs per criterion from these annotations, so a criterion implemented without one still shows as a gap. A criterion flagged `is_done: false` stays pending until its impl annotation exists; once it does, `spex coverage` reports its missing test (and contract, where required) as a gap too.

Place each annotation on the smallest unit that actually satisfies the criterion — a specific field, function, or handler — not on the file, the enclosing type, or a whole module. Widen the placement only when the criterion's scope genuinely spans that boundary (e.g. an endpoint, contract). Keep the total number of annotations minimal.

## Step 3 — Mark the specs in progress

For every spec the work implemented or advanced — the plan's `Specs`, or the specs you identified in Step 1 — open `<spex-dir>/specs/<spec-id>.yaml`:

- If `status:` is absent or `planned`, set it to `in-progress` (add the line if absent). Never set it to `active` here — this skill doesn't add tests, so it can't know a criterion is actually done.

Touch only the `status` line — leave the rest of each spec, including `is_done`, untouched.

## Step 4 — Verify

Run formatters, linters, and only the existing tests related to the change (those covering the changed code), not the whole test suite. Skip tests when there are none. For each failing test, compare it with the spec: update the test when the spec or the request now requires different behavior, otherwise fix the implementation. Never change a test only to make it pass.

Prove the work respects the governing rules:

```sh
spex check --package <package-a> <package-b>
```

## Step 5 — Report

Summarize the run:

- Which units of work completed.
- Which specs you set to `in-progress` (or left as-is), and which of their acceptance criteria are not implemented yet.
- The format, lints, related tests (or that there were none) and `spex check` run outcome.
- Which existing tests you updated, and why.
- Whether every step of the plan is `completed`, when there is one. Leave the plan file in place: review and testing still read it.

## Step 6 — Point to the next skill

Ask the user to do an optional review with `spex-review`, then to add test coverage for the change with `spex-test`.

---

# Project

Everything above `Project` is overridden on `spex update`, any project specific data should be added here
