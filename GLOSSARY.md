# Glossary

Terms used in this project that are likely to be unfamiliar or misread. A term is added only when it has already caused confusion or probably will. Common terms don't belong here.

## Vendored

A dependency is **vendored** when a copy of its source code is committed into this repository, usually under a `vendor/` directory, and builds use that copy instead of downloading the dependency at build time. In Go, `go mod vendor` does this.

Why it matters here:

- **Builds don't depend on the network or on anyone else's server.** If an upstream repository or package registry disappears or is compromised, the build still uses the exact code that was reviewed.
- **The exact code is in the history.** Every change to a dependency shows up as a reviewable diff in this repository, not as a version number changing in a lock file.

Vendoring is different from forking:

- A **fork** is a separate repository, a copy of an upstream project, where changes to that project are made and maintained (see [DEPENDENCIES.md](DEPENDENCIES.md)).
- A **vendored copy** is a snapshot of a dependency, taken from upstream or from a fork, placed inside this repository so builds use it.

A dependency can be both: maintained in a fork and vendored into this repository from that fork.
