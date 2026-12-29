# Managed section

`AGENTS.md` and every bundled skill file, `SKILL.md` or reference, split at a `# Project` marker into a managed section kept in sync by `spex update` and a user section that `spex update` never touches. [spex-init-cli-cmd.md](../cli/spex-init-cli-cmd.md) writes the split, [spex-update-cli-cmd.md](../cli/spex-update-cli-cmd.md) honors it.

## Acceptance criteria

- MUST split `AGENTS.md` and every bundled skill file, `SKILL.md` or reference, at a `# Project` heading, the marker.
- MUST end every framework `SKILL.md` with a `# Project` section for project-specific additions.
- MAY end a bundled reference with a `# Project` section when projects are expected to extend it.
- MUST treat everything above the marker as managed: `spex update` rewrites it with the version shipped in the installed binary.
- MUST treat everything from the marker onward as the user's own: `spex update` preserves it, even in a file whose bundled version has no marker.
- MUST overwrite a local file without the marker in full, since managed and user content cannot be told apart in it.
- MUST keep an existing `AGENTS.md` content, when `spex init` adopts it, as the user's own section below the marker.
- MUST inline the bundled [glossary](../../docs/glossary.md) in the managed section of `AGENTS.md` where `spex init` writes it and `spex update` rewrites it, so an agent knows the framework's terms without opening another file.
- MUST NOT write the glossary as a file of its own in the project, since `AGENTS.md` carries it.
