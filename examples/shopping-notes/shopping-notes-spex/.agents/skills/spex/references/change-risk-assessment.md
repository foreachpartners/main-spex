# Change risk assessment

Rate a change from its diff, not from what its author says about it:

- **Low** — docs, copy, tests, internal-only code, additive changes behind a flag. Can merge once checks are green.
- **Medium** — ordinary product changes. Standard review.
- **High** — security, auth, payments, data migrations or deletion, breaking changes to a public API or contract, CI or deploy config, changes that are hard to roll back. Careful review.

A change to an area the package's skill marks as sensitive is at least Medium. When a change fits several levels, or when unsure, take the higher one.

---

# Project

Everything above `Project` is overridden on `spex update`, any project specific risk levels should be added here and win over the ones above
