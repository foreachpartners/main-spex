---
name: spex-review-rule
description: Review the code changed since a starting point (commit, branch, tag, or PR) — is it correct, secure, and in line with the governing cross-cutting rules and coding standards? Use when the user wants to review the code of a diff, branch, or PR, check it against the package's rules, or asks to "review rules since X".
---

Rule-axis review of the code changed since a starting point. The governing rules are the standard the code is held to, not the limit of the review: code that meets every rule can still be wrong or unsafe, and that is a finding too. Whether the code does what its spec asks is the job of `spex-review-spec`.

## Process

### 1. Resolve the starting point

Use the starting point the user gave (a commit, branch, tag, or PR), otherwise `HEAD` for uncommitted changes or the merge-base with the base branch for a feature branch, and ask the user when unclear.

### 2. Identify the rules source

Use the packages the user provided, otherwise the packages affected by the changes. Run `spex rules --package <package-a> <package-b> --fields id path title description acceptance_criteria examples --output <tmp-path>` for them, then read `<tmp-path>` for the governing rules.

Then read each package's skill, `<agent-root>/.agents/skills/<package-name>/SKILL.md`, and its `references/review.md`, when they exist: what earlier reviews of the package got wrong or missed.

### 3. Run automated checks

Run `spex check --package <package-a> <package-b>` for the same packages. Every reported violation is a hard finding — the check already proved it, not a judgement call.

### 4. Review

Read the changes as a code reviewer, with the rules in mind. Report under `## Findings` — per file/hunk where relevant:

- **Bug** — code that gives a wrong result, crashes, or loses data: name the input or state that triggers it and what goes wrong.
- **Security problem** — a hole the changes open: name who can exploit it and how.
- **Rule violation** — every `spex check` violation from step 3, cited as reported, and every place the diff violates a documented rule, citing the rule (file + the rule).

A bug or security problem needs no rule or acceptance criterion behind it, only a concrete trigger. Without one, it is not a finding.

Skip anything tooling enforces beyond what `spex check` already reported.

### 5. Suggest improvements, if any

Most changes need none: no improvements is a normal, good result, so never look for something just to fill the section. Suggest one only when you can name what it concretely gains here, not in theory, and you would ask for it in a review yourself. When in doubt, leave it out. Without any, omit the `## Improvements` section.

What can qualify, in the same changes, for code with no finding against it:

- **Simplicity** — a simpler way to get the same behavior.
- **Clarity** — code whose logic and impact a reader cannot fully understand from its immediate context.
- **Reuse** — code that repeats what the codebase or a dependency already does.
- **Performance** — avoidable work that matters at realistic sizes, such as a query in a loop.
- **Robustness** — a likely failure handled poorly, such as an error message that hides the cause.
- **Smell** — a match in the **smell baseline** below, a fixed set of Fowler code smells.

Every improvement is a judgement call, never a violation, and doesn't count as a finding. A documented rule always wins: never suggest what a rule forbids, and suppress a smell a rule endorses. For each, give the file and line, name the smell if it is one ("possible Feature Envy"), and say what to change and what it gains.

Each smell reads _what it is_ -> _how to fix_; match it against the diff:

- **Mysterious Name** — a function, variable, or type whose name doesn't reveal what it does or holds. -> rename it; if no honest name comes, the design's murky.
- **Duplicated Code** — the same logic shape appears in more than one hunk or file in the change -> extract the shared shape, call it from both. If duplication is simple and abstraction makes it less readable -> leave it as is, simplicity and readability always wins.
- **Feature Envy** — a method that reaches into another object's data more than its own. -> move the method onto the data it envies.
- **Data Clumps** — the same few fields or params keep travelling together (a type wanting to be born). -> bundle them into one type, pass that.
- **Primitive Obsession** — a primitive or string standing in for a domain concept that deserves its own type. -> give the concept its own small type.
- **Repeated Switches** — the same `switch`/`if`-cascade on the same type recurs across the change. -> replace with polymorphism, or one map both sites share.
- **Shotgun Surgery** — one logical change forces scattered edits across many files in the diff. -> gather what changes together into one module.
- **Divergent Change** — one file or module is edited for several unrelated reasons. -> split so each module changes for one reason.
- **Speculative Generality** — abstraction, parameters, or hooks added for needs the spec doesn't have. -> delete it; inline back until a real need shows.
- **Message Chains** — long `a.b().c().d()` navigation the caller shouldn't depend on. -> hide the walk behind one method on the first object.
- **Middle Man** — a class or function that mostly just delegates onward. -> cut it, call the real target direct.
- **Refused Bequest** — a subclass or implementer that ignores or overrides most of what it inherits. -> drop the inheritance, use composition.

End with a one-line summary: total findings, the worst issue (if any), and total improvements (if any).

---

# Project

Everything above `Project` is overridden on `spex update`, any project specific data should be added here
