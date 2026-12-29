---
name: spex-review
description: Review the changes since a starting point (commit, branch, tag, or PR) along both axes at once — rules (is the code correct, secure, and in line with cross-cutting conventions and coding standards?) and specs (is the implementation of the spec's acceptance criteria correct?). Uses spex-review-rule and spex-review-spec skills. Use when the user wants to review a branch, spec, a PR, or work-in-progress changes.
---

## Process

### 1. Resolve the spec

Use the spec the user provided. Otherwise resolve it from the current work: the feature branch diff against its base branch (`git diff <base-branch>...HEAD`) and the uncommitted changes (`git diff HEAD`). Take the specs changed in them and the specs named by `spec:` annotations in the changed code. Ask the user when no spec resolves.

### 2. Resolve the starting point

Use the starting point the user gave (a commit, branch, tag, or PR), otherwise `HEAD` for uncommitted changes or the merge-base with the base branch for a feature branch, and ask the user when unclear.

### 3. Spawn both sub-agents in parallel

Run the `spex-review-rule` and `spex-review-spec` skills as **parallel sub-agents**, so they don't pollute each other's context. Spawn both in a single message.

**Rule sub-agent prompt** — include:

- The starting point resolved in step 2.
- The packages to take rules from: the ones the user provided, otherwise those listed in the spec's `packages`.
- The instruction: "Invoke the `spex-review-rule` skill via the Skill tool against the changes since this starting point. Report its findings and improvements back verbatim."

**Spec sub-agent prompt** — include:

- The spec ID(s) to review.
- The instruction: "Invoke the `spex-review-spec` skill via the Skill tool for this spec. Report its findings back verbatim."

If the spec is missing, skip the spec sub-agent and note this in the final report.

### 4. Aggregate

Present the two reports under `## Rules` and `## Specs` headings, verbatim or lightly cleaned, and the rule report's improvements last under `## Improvements`. Do **not** merge or rerank findings.

The two axes are deliberately separate because a change can pass one and fail the other: sound code that follows every rule but implements the wrong thing is a **Rule pass, Spec fail**; code that does exactly what the issue asked but has a security hole or breaks the project's conventions is a **Spec pass, Rule fail**. Reporting them separately stops one axis from masking the other.

End with a one-line summary: total findings per axis, and the worst issue _within each axis_ (if any). Don't pick a single winner across axes — that's the reranking the separation exists to prevent.

### 5. Point to the next skill

Once both axes have no findings (or the user has resolved what they want to resolve), offer to add test coverage for the change with `spex-test`.

---

# Project

Everything above `Project` is overridden on `spex update`, any project specific data should be added here
