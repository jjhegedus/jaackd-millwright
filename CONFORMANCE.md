# Conformance

These are the intended rules. None of them is implemented yet.

## The test is the arbiter

Something is either built to spec or it isn't. Conformance is decided by running the tests, not by anyone's approval, including mine. There is no certification body, no review board, and no registration step.

If something passes the tests but violates the intent, the tests have a gap. The fix is a new or better conformance point, never a ruling on that implementation.

## Conformance points

- **Atomic.** Each point is one independently testable requirement with its own pass/fail result.
- **Immutable and content-addressed.** A point is identified by the hash of its requirement, test procedure, tolerances, and evidence rules. Changing a point creates a new point. The old one still exists.
- **Dependencies are part of identity.** A point's hash includes the hashes of the definitions it depends on (units, frames, interface types, fixture specs). Changing a shared definition changes the identity of every dependent point, so re-validation spreads exactly as far as the change does.
- **Applicability is explicit.** Which points apply to what is itself defined, versioned, and content-addressed. Nothing gets to declare itself out of scope of the hard points.

## No implicit composition

Points are not additive. Passing point 1 and point 2 does not mean anything about the two together.

A group of components has no requirement to work together by default. If an aggregating entity needs its components to work together, it adds explicit conformance points for that. A point that checks other points is still just a point, with its own definition and its own pass/fail result.

For example, components inside an aggregate are not required to use the same distance or time units unless the aggregate adds a point requiring it.

Tooling may report integration gaps it can see, such as connected interfaces with differing units and no point covering the connection. Those reports are informative only. They never change a conformance result.

## Design first, then implementation

1. **Design conformance.** The design is validated against the data model before anything is built. Every interface quantity must fully declare its units, reference frame, and semantic meaning. Declaration is mandatory; uniformity is not. Design validation forces the decisions to be made and guarantees semantic and unit correctness.
2. **Implementation conformance.** The implementation is validated against a validated design. Implementation testing checks values: a correctly typed field can still hold a wrong number.

Any design change discovered during implementation produces a new design identity, and design conformance runs again before implementation results against it mean anything.

Value tests use inputs and tolerances that can distinguish the plausible errors: non-zero, asymmetric values, distinct per axis, with tolerances tighter than the smallest error that matters.

## Validation is point-in-time

A validation event records what passed, against what, by which validator, and when. Something validated against a validated element is validated as of that moment, even if other items in the chain later become invalid. Nothing is revoked retroactively.

Every event records its inputs, which forms a provenance graph. If a validator is later found to have had a latent defect at the time it was used, everything downstream of it can be found and re-validated by another path. The fix for the defect is a new conformance point that would have caught it.

How old a result can be before it's too old is policy applied to the record: set by whoever relies on it, or by re-validation intervals defined per element type.

## Evidence

- Results are signed and reproducible. Anyone can re-run the tests and should get the same answer.
- Software conformance runs in CI.
- Physical conformance runs in CI too, with test rigs in the loop.

## Test rigs

- A test rig is held to the same standard as everything else. It has to pass conformance before it's used for testing.
- One initial test setup is validated externally and trusted. After that it's just one validated element among many, with no special status.
- Rigs sign their results and record their calibration checks, so every result traces back through what it was measured with.
- Agreement between independently built rigs is stronger evidence than any single rig.
- Destructive tests (fatigue, overload, failure) consume parts and get special handling and a slower cadence.
- Conformance of a design to its points comes first. Conformance of each built unit to the design comes second, using sampling rules defined in the spec where testing every unit isn't practical.

## Incremental adoption

You conform to the points you care about today and add more when you need or want them. A conformance claim is precise: it names exactly which points passed, under which validators, and when.
