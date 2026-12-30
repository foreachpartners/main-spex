# Changelog

Public-facing and major changes to spex, following [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). Versions match `Cargo.toml` (`cli_version` in `spex.yaml`). `spex update` prints the entries newer than the version it's updating from.

## [0.41.0] - Unreleased

- Added a gitignored `scratch/` folder in the spex directory for temporary files you want to open but not commit.
- Added a non-failing warning to `spex coverage` for a fully covered spec whose criteria or status are not marked done yet.
- Changed the `spex-assembly-line` skill to run faster on large projects by doing each check only in the step that needs it:
  - `spex-implement` and `spex-fix` run only the tests related to their edits, leaving the whole test suite to `spex-test`.
  - `spex-implement` and `spex-test` update existing tests the change made outdated.
  - A new finalize step checks `spex coverage`, completes the specs and deletes the finished plan, instead of `spex-implement` and `spex-test`. When you run skills one by one, the definition of done in `AGENTS.md` covers it.

## [0.40.0] - 2026-12-29

- Added an optional `data` field to acceptance criteria for details of the criterion, for example structured data with deep nesting.
- Changed the commit message format rule to reference a single acceptance criterion as `<Spec ID>#<AC ID>`, keeping the bare spec ID for a commit that covers several criteria of one spec.
- Changed the `spex-assembly-line` skill's report to describe only the outcome of the run — whether the job is done, any out-of-scope changes, and a one-line summary of fixes — instead of each pass's and agent's findings.
- Added a criterion to the `ddd-conventions` rule to wrap a collection in its own domain type once the domain enforces a rule over the collection as a whole.
- Added the `spex-judge` skill, which reviews a pull request, rates its risk itself, and approves it when it is low or medium risk with no major findings, or leaves it for a person, commenting its findings and possible improvements.
- Added the `spex-retro` skill, which looks back over the last merged pull requests and turns what people had to point out into checks, rules, specs and review notes, so the next reviews catch it.
- Changed the `spex-review-rule` and `spex-review-spec` skills to always read the package skill and its review notes.
- Changed package skills to let `references/review.md` also hold what a review missed and a person caught (see the migration guide).
- Changed the `spex-create-pr` skill to rate payments and breaking API or contract changes as high risk.
- Changed `spex update` to keep a `# Project` section in any framework skill file, not only in `SKILL.md`, and added one to the change risk levels and the PR template.
- Changed the `spex-review-rule` skill to review the code itself and not only its rules, so it also reports bugs and security problems no rule covers, and to list code smells and other optional improvements apart from its findings, with `spex-assembly-line` fixing only the improvements worth it.

## [0.39.0] - 2026-12-01

- Changed the `spex-assembly-line` skill to run the rule and spec reviews in parallel and their fixes one after the other, rerunning the reviews only after substantial fixes. Also limited review reruns to substantial changes. This speeds up the overall execution of the `spex-assembly-line` skill.
- Changed the spec schema and the `spex-spec` skill to focus a spec's `description` on intent instead of summarizing its acceptance criteria.
- Changed the rule schema and the `spex-rule` skill to focus a rule's `description` on intent instead of summarizing its acceptance criteria.
- Added a 7-day minimum release age (dependency cooldown) to the `dependencies-rules` rule, so a freshly published compromised version is not installed; set it in each package that takes the rule.

## [0.38.0] - 2026-11-24

- **Breaking**: Changed spec annotations from `@spec <kind>` to `spec:<kind>` and the commit tag from `@spec` to `spec:ref`, so quoting them in a commit, pull request, issue or chat no longer mentions a GitHub user; rewrite existing annotations (see the migration guide).
- Changed the core discipline in the managed `AGENTS.md` and the `spex-fix` and `spex-assembly-line` skills to improve the guidance agents follow.
- Changed the definition of done in the managed `AGENTS.md` to require marking traced acceptance criteria done and fully done specs `active`.
- Changed the `password-policy` library spec to reject a password equal to the service name or one of the user's own identifiers.
- Changed the `openapi-conventions` rule to allow a union of one schema and `{type: "null"}` without a discriminator, so a `$ref` can be made nullable without repeating its schema inline.

## [0.37.0] - 2026-11-14

- Removed the `CLAUDE.md` symlink `spex init` wrote next to `AGENTS.md`, since Claude Code now reads `AGENTS.md` itself; delete the old link (see the migration guide).
- Added mockups to the `spex-contract` and `spex-review-spec` skills, so a design reference can link static HTML pages kept in the package instead of a Figma frame.
- **Breaking**: Added the required `project_short_name` to `spex.yaml`, so set one for your project (see the migration guide).
- Added the `db-migrations-with-declarative-seed` rule, which keeps the schema and changes to existing rows in migrations, and the data the app needs and test fixtures in seeds written as their current state.
- **Breaking**: Changed the `naming-convention` rule to prefix config and env variables with the project short name instead of the project name, so rename them or keep the old prefix locally (see the migration guide).

## [0.36.0] - 2026-11-09

- Added a contract check to the `spex-review-spec` skill, comparing the implementation with the Figma frame or the OpenAPI operations.

## [0.35.0] - 2026-11-08

- Changed the `spex-spec` skill to read the PRD when editing an existing spec too, so a change stays in line with the product's goal.

## [0.34.0] - 2026-11-07

- Added `references/review.md` to every package skill, where a review writes down the rare thing that cost it real time, so the next review of that package does not repeat it (see the migration guide).
- Changed the traceability guidance in the `AGENTS.md` template to place trace comments on the code that performs the behavior of an acceptance criterion, not on a field or other declaration that only holds data.
- Removed the `spex-cavemen` skill, so delete its folder from `.agents/skills` (see the migration guide).
- Changed the `spex-grill-me` skill to check the project's specs and contracts when the grilled subject touches something that already exists, and to flag where the plan contradicts or outgrows them.
- **Breaking**: Changed every `coverage_ignore` entry to require a `reason`, so a waiver says why a requirement cannot be proven; add one to each existing entry (see the migration guide).
- Changed the `spex-spec` skill to waive the test of a criterion that requires some behavior not to happen and cannot be tested meaningfully, with the reason, instead of leaving it to a placeholder test.
- Changed the traceability guidance in the `AGENTS.md` template to leave a layer waived by `coverage_ignore` untraced.

## [0.33.1] - 2026-11-06

- Changed the `testing-rules` rule to order its acceptance criteria as `spex check` requires, so a project that takes it no longer fails `ac-ordered`.

## [0.33.0] - 2026-11-06

- Moved the step of the `spex-implement` skill that updated package skill documentation to package skill itself with focus on important changes.
- Changed the `testing-rules` rule to require a test setup optimized for speed and free of flaky tests, so tests never slow down AI-driven development.
- Changed the `openapi-conventions` rule to recommend tagging standalone endpoints that fit no other group with `general`.
- Changed the `openapi-conventions` rule to follow the Zalando RESTful API guidelines loosely and to allow a single verb as the last path segment for non-CRUD actions (`POST /auth/login`), forbidding only standard-method verbs in paths (`POST /create-user`).

## [0.32.2] - 2026-11-05

- Changed the `openapi-conventions` rule to require exactly one tag on every operation, declared in the top-level `tags`.

## [0.32.1] - 2026-11-05

- Changed the `spex-spec` skill and the glossary to state that an acceptance criterion's id doubles as its short title.
- Changed the spec, acceptance criterion and rule ids to allow up to 50 characters instead of 40.

## [0.32.0] - 2026-11-05

- Changed the `spex-create-pr` skill to add more visualisation for faster change understanding and review.

## [0.31.2] - 2026-11-05

- Changed the `spex-spec` skill to interview you with `spex-grill-me`, one question at a time, about what is missing or ambiguous.

## [0.31.1] - 2026-11-04

- Changed the `spex-update` skill to install the latest CLI with `cargo install main-spex` before it reads the migration steps, so they come from the new release.
- Removed `docs/glossary.md` from the files `spex init` and `spex update` write, since `AGENTS.md` inlines the glossary; delete the old copy (see the migration guide).

## [0.31.0] - 2026-11-04

- Changed `AGENTS.md` to inline the glossary, so agents know the framework's terms without opening another file.
- **Breaking**: Removed `--ai` from `spex specs` and `spex rules`, which now always print the `path` of each file and every field, so drop it from your scripts (see the migration guide).
- Added `--search` and `--fields` to `spex specs` and `spex rules` to print only the specs or rules containing a keyword, or only some of their fields.
- Added `spex lib specs` to print or search by keyword the specs library of ready-made specs for common capabilities, such as `password-policy` and `email-policy`, which the `spex-spec` skill finds and offers as a draft when you create a spec for a matching capability.
- Changed `spex check` to forbid blank lines between the keys of a spec or rule file, so a blank line visually separates one entry from the next in the output of `spex specs`, `spex rules` and `spex lib`.
- Added `spex lib rules` to list, search and copy the bundled rules, so the `spex-setup` skill picks the rules that fit each package, and the `spex-rule` and `spex-update` skills offer matching and new ones.
- **Breaking**: Changed `spex init` and `spex update` to stop deploying bundled rules: a project takes the ones it needs with `spex lib rules --copy`, and `spex update` only keeps the rules it already holds in sync (see the migration guide).
- **Breaking**: Removed `rules_unused` from `spex.yaml`, which its schema now rejects (see the migration guide).

## [0.30.5] - 2026-11-03

- Changed the `openapi-conventions` rule to require one `example` or `examples`, never both, on every request and response body.

## [0.30.4] - 2026-11-02

- Changed the package skill template to say its project structure paths are relative to the package `path` that `spex info` prints to ensure agent reads correct location from the first try.
- Changed the `spex-create-skill` skill to say "framework skill" instead of "bundled skill", to tell them from package skills.

## [0.30.3] - 2026-11-01

- Changed the `spex-test` skill to remove a spec it sets `active` from the `blocked_by` of the specs it unblocks.

## [0.30.2] - 2026-11-01

- Changed `spex info` to print each contract `path` as an absolute path, like the other paths.

## [0.30.1] - 2026-10-31

- Changed the package skill template to keep the project structure general instead of listing every file.

## [0.30.0] - 2026-10-31

- Changed the `spex-rule` skill to set `sync_with_upstream: false` on a bundled rule it edits, so `spex update` keeps the change.
- Changed the `spex-create-skill` skill to put edits to a bundled skill below its `# Project` marker, or to set `metadata.sync-with-upstream: false` when they must go above it, so `spex update` keeps them.

## [0.29.4] - 2026-10-30

- Changed the `spex-spec` skill to leave out of a spec what belongs in its contract, such as API status codes and response properties.

## [0.29.3] - 2026-10-29

- Added new `postgres-conventions` Postgres naming and column-type conventions rule.
- Changed `spex-rule` and `spex-spec` skills to state the reason beside a criterion whose why is not obvious.

## [0.29.2] - 2026-10-28

- Changed the Self-Documenting Code rule in `AGENTS.md` to allow a short comment where a name cannot carry the meaning.

## [0.29.1] - 2026-10-28

- Changed the `openapi-conventions` rule to require plural collection names, resource-named path parameters, and no verbs in URL paths.

## [0.29.0] - 2026-10-24

- Added new `cqrs-conventions` Command Query Responsibility Segregation conventions rule.
- Added new `ddd-conventions` Domain-Driven Design conventions rule.
- Added the `spex-fix` skill, which fixes a reported problem at its root cause and stops to ask when the fix is major.
- Added the `spex-create-pr` skill, which opens a pull request filled from the repo's PR template and labeled with a risk level for the reviewer.
- Added a `spex check` warning for a rule no package lists, suggesting to delete it.
- Changed the `spex-update` skill to ask which packages use each newly deployed rule and to delete the ones no package uses.
- Changed the `spex-assembly-line` skill to run each review in its own agent instead of in the orchestrator.
- Changed the `spex-assembly-line` skill to fix review findings with `spex-fix` and to stop the run when a fix is major.
- Changed `spex-test` skills to offer `spex-create-pr` as the next step.

## [0.28.0] - 2026-10-23

- **Breaking**: `prd` is now a required field of `spex.yaml`. See the migration guide.
- **Breaking**: `spex check` errors on any file declared in `spex.yaml` (`prd`, contract paths) that does not exist. See the migration guide.

## [0.27.2] - 2026-10-23

- Changed the `spex-prd` skill to keep capabilities high level instead of capping them at about ten.

## [0.27.1] - 2026-10-23

- Changed the `spex-spec` and `spex-review-spec` skills to read the PRD when the project has one.

## [0.27.0] - 2026-10-22

- Added the `spex-prd` skill, which writes the project's PRD and records its path in the new optional `prd` field of `spex.yaml`.

## [0.26.1] - 2026-10-18

- Changed the `spex-rule` skill to also remove a rule, adding it to `rules_unused` so `spex update` does not redeploy it.

## [0.26.0] - 2026-10-17

- **Breaking**: a spec must now set `packages`. See the migration guide.

## [0.25.0] - 2026-10-16

- Added `exclude` globs to a package entry in `spex.yaml` and to `spex.package.yaml`; `spex check` and `spex coverage` skip the matching files of that package.

## [0.24.0] - 2026-10-16

- **Breaking**: `ignored_errors` is now `check_ignore`. See the migration guide.
- **Breaking**: `coverage_ignore` in `spex.package.yaml` now waives a requirement for its own package only. See the migration guide.
- **Breaking**: removed the root `coverage_ignore` of `spex.yaml`; a waiver for a whole spec goes in the spec. See the migration guide.
- Added `coverage_ignore` to a package entry in `spex.yaml`.
- Changed `spex check --fill-preexisting-errors` with `--package` to write the baseline to each selected package's `spex.package.yaml`.

## [0.23.4] - 2026-10-15

- Changed `spex coverage` to list every `in-progress` spec under its status group, with the criteria not implemented yet.

## [0.23.3] - 2026-10-15

- Changed `spex check` to also give the `status` warning to a spec with no acceptance criteria.

## [0.23.2] - 2026-10-15

- Changed `spex check` to validate `@spec` annotations in markdown files, so markdown contracts are checked.

## [0.23.1] - 2026-10-15

- Changed `spex check` to always run the spex directory's conformance and spec checks, whatever `--package` or `--files` select.

## [0.23.0] - 2026-10-15

- Changed `spex init` to create `.claude` as a real directory and link only `.claude/skills`. Existing projects: see the migration guide.

## [0.22.0] - 2026-10-15

- **Breaking**: `spex update` now syncs a bundled rule that sets no `sync_with_upstream`; set `sync_with_upstream: false` to keep local changes. See the migration guide.
- Changed `spex update --migration-guide` to print steps newest first and accept `MAJOR` and `MAJOR.MINOR` versions.
- Changed `spex update` to require `agent_root` in `spex.yaml`.

## [0.21.4] - 2026-10-15

- Added `spex update --migration-guide <from_version>`, which prints the migration steps after a version; the `spex-update` skill applies them before updating.

## [0.21.3] - 2026-10-15

- Changed `spex info` to merge every package's `spex.package.yaml` into its output.

## [0.21.2] - 2026-10-15

- Changed `spex init` to name the spex package `spex` in `single-repo` and `monorepo`.

## [0.21.1] - 2026-10-14

- Changed the `package-dir` check of the `naming-convention` rule to run only in the `multi-repo` layout.

## [0.21.0] - 2026-10-14

- **Breaking**: a spec's `scope` is now `packages`. See the migration guide.
- **Breaking**: `spex coverage` and `spex specs` take `--package` instead of `--scope`.

## [0.20.0] - 2026-10-14

- **Breaking**: "workspace" is no longer a spex term; a script check's `run: workspace` is now `run: project`. See the migration guide.

## [0.19.1] - 2026-10-14

- Changed the artifact chain to start at the PRD, which replaces the BRD.
- Changed the single-source-of-truth rule in the managed section of `AGENTS.md` to cover business rules, behavior, contracts, and configuration values.

## [0.19.0] - 2026-10-12

- Added the `single-repo` and `monorepo` layouts to `spex init`; existing projects must add `layout` and `agent_root` to `spex.yaml`. See the migration guide.
- **Breaking**: a workspace repository is now a package: `repositories` is `packages`, `--repo` is `--package`, `run: per-repo` is `run: per-package`, and `spex.repo.yaml` is `spex.package.yaml`. See the migration guide.
