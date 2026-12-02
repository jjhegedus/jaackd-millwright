# Dependencies

How upstream code is used, forked, and kept current.

## Fork by default

Everything this project depends on is forked. CI keeps each fork current with upstream, builds it from source, and runs the tests. That gives full audit control, reproducible builds, and no dependence on any upstream's pace or survival.

## Upstream first

General fixes and improvements (spec bugs, validation gaps, anything useful beyond this project) go upstream as pull requests. The goal is to keep each fork's delta small.

## Keep extensions outside the core

Where a dependency offers an embedding API or extension points, project-specific functionality lives in this project's own packages, not in modified upstream code. If upstream lacks the needed hook, the first request upstream is for the extension point, not the feature.

## When upstream says no

A rejected pull request becomes a carried patch:

- Carried patches are kept as discrete commits on top of upstream (a patch queue), not merged into the main line.
- CI rebases the queue onto each upstream release, runs the tests, and flags the specific patch that conflicts.
- Patches touch as few upstream lines as possible, isolated by build tags or separate files where the language allows.

If the queue grows into core upstream code, or upstream heads somewhere this project doesn't want to follow, the fork becomes a deliberate hard fork: upstream is no longer tracked, and only selected changes are cherry-picked. That decision is made on purpose, not by drift.

## Cross-checking

Where independent implementations of the same standard exist, CI checks them against each other. For SysML v2, the primary parser is cross-checked against the OMG pilot implementation. Disagreement between independent implementations surfaces errors that one implementation alone won't.

## Supply chain

- Toolchains are pinned.
- Dependencies are [vendored](GLOSSARY.md#vendored).
- Upstream diffs are reviewed before they're merged into a fork.
- Releases and generated artifacts are signed, with provenance.

This project is the trust anchor for everything it ships, including the code it didn't write.
