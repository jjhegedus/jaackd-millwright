# Governance

The **Current process** section describes what is enforced today. Everything after it describes the intended long-term process, most of which isn't implemented yet. The process is built up one step at a time, and each step updates the Current process section in the same change that implements it.

## Current process

### Rules on `main`

Enforced by the GitHub ruleset defined in [`.github/rulesets/protect-main.json`](.github/rulesets/protect-main.json), with no bypass for anyone, including the owner:

- **Every change arrives through a pull request.** This applies to everyone, the owner included. No approvals are required while the owner is the only reviewer.
- **Every commit must be signed and verified.**
- **History is linear.** No merge commits.
- **Force pushes are blocked.**
- **Deleting `main` is blocked.**

### How a change gets in

1. Make the change on a branch and open a pull request against `main`.
2. Review the diff.
3. Merge locally as a single signed commit that fast-forwards `main`:

   ```bash
   scripts/merge-pr.sh <pr-number>               # commit summary defaults to the PR title
   scripts/merge-pr.sh <pr-number> -m "summary"  # or give one
   scripts/merge-pr.sh <pr-number> --dry-run     # show what would happen; push nothing
   ```

   The script shows the changes and the commit message and asks before committing. It credits every author on the branch with a `Co-Authored-By` trailer, verifies the signature before pushing, then deletes the PR branch. It handles branches in this repository only, not PRs from forks.

   What it does, step by step:

   ```bash
   git fetch origin
   git switch -C merge-pr origin/<branch>
   git rebase origin/main   # bring the branch up to date first; resolve any conflicts
   git reset --soft origin/main
   git commit -S        # message: summary, then "PR #<n>" and a Co-Authored-By trailer per contributor
   git push --force-with-lease origin HEAD:<branch>   # the PR now holds the signed commit
   git push origin HEAD:main                          # fast-forward; GitHub marks the PR merged
   ```

The rebase matters: without it, a branch made before other changes landed would silently undo them when squashed.

The GitHub merge buttons aren't used. A merge made on GitHub is signed by GitHub, not by the person accepting the change. Every commit on `main` is signed by the person who accepted it, and contributors are credited in `Co-Authored-By` trailers so authorship stays in the repo.

### Repository settings as code

Rulesets are defined as JSON files in [`.github/rulesets/`](.github/rulesets/), not configured by hand in the GitHub UI.

- **Changing a ruleset is an ordinary change.** Edit the JSON file and go through the pull request process above. The change is reviewed, signed, and kept permanently in history.
- **The owner applies merged rulesets.** After the change is on `main`, the owner runs `scripts/rulesets.sh apply` from a clean, up-to-date checkout of `main` whose head is a verified signed commit. The script shows what will change and asks before applying. It uses the owner's own credentials. No admin credentials are stored in CI or anywhere else.
- **Anyone can check for drift.** `scripts/rulesets.sh check` compares the live rulesets with the committed files and reports anything missing or different. It's read-only. A CI job will run it automatically once CI exists.
- **The GitHub UI isn't used to change rulesets.** A change made there shows up as drift.

Requirements: `gh` (authenticated), `jq`, and `gpg.ssh.allowedSignersFile` configured so `git verify-commit` works.

### Who can write

- **Owner:** full access, subject to the rules above.
- **Claude (GitHub App):** can push branches and open pull requests. It can't change `main` except through the process above.
- **Everyone else:** can fork and open pull requests.

## What governance does and doesn't decide

Governance decides what goes into this repo: models, conformance points, tooling, and process. It does not decide whether anything conforms. Conformance is decided by tests (see [CONFORMANCE.md](CONFORMANCE.md)).

## Process as code

The process is defined in a model, and the tooling enforces it.

- **The repo is the system of record.** Membership, roles, voting weights, and votes live in this repository as signed records, not in any hosting platform.
- **Tallies are deterministic.** Anyone can clone the repo and recompute every decision from its history.
- **Hosting is an adapter.** Branch protection, required checks, and teams on GitHub (or wherever) are generated from the repo's governance state. Moving to another host means writing a new adapter, not reconstructing history.
- **Documentation and enforcement are generated from the process model.** Contribution docs and the rule tables are generated. A small, pinned, audited engine consumes the rule tables. Process changes are data changes, not code changes.
- **Genesis and amendment are explicit.** The process model has a defined starting state, and changing the rules that govern rule changes takes a higher bar than ordinary changes.

## Who votes

Right now I'm the only voting member. The voting system is in place from day one anyway, so the record is complete from the start.

When it makes sense, I'll add people. The admission criteria will be written down before they're first used, so nobody is admitted ad hoc.

## Voting weight

Voting weight may eventually be based on contribution rather than one vote per person. If it is, it comes with safeguards, because contribution-weighted voting can be captured by whoever can pay people to contribute:

- Weight is credited only for contributions that other weighted members accepted.
- Weight is earned per domain (for example parts library, core model, process), not globally.
- Weight decays over time, so it reflects current involvement.
- No single person, and no single employer or affiliation, holds more than a capped share of the total.
- Changes to the core model and to the process itself require a supermajority and a waiting period.

These safeguards are defined now, while there's only one voter, so they can't look like incumbents changing the rules later.

## Contributions

Pull requests are welcome. Contributions are untrusted input until reviewed: the core model and the process require review, and everything is signed. Contributions to the parts library are open; changes to the core model and process go through an RFC.

## No corporate capture

This project is not a business and isn't heading toward one. There is no trademark registration and no foundation. The name is protected by public use, and the meaning of "conformant" is protected by the tests themselves.

If a fork does it better, I may join the fork. If I think I can do better, I'll fork again.
