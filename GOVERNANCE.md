# Governance

These are the intended rules. Most of them aren't implemented yet.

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
