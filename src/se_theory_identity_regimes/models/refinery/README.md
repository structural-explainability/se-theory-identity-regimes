# Refinery Models

Partial models for exploring identity regimes
using [Refinery](https://refinery.tools/).

The models are run and checked by
[se-formal-model-kit-java](https://github.com/structural-explainability/se-formal-model-kit-java)
(0.2.0 or later). This folder holds only problems, scenarios, and expected outcomes;
it contains no runner or fetch code.

## Purpose

`SE.IdentityRegimes.Model.Fork` models the BF split on plain referents.
A fork declares only a change of branch; whether a continuation stays at the locus,
or is the same object, is a separate warrant (`Colocated`, `FreshObject`, `SameObject`).
Without a warrant the locus and object verdicts are `mix`.

That `mix` is a verdict over the steps of a fork model: some keep the invariant,
some break it. Refinery can put the same definitions to two different uses:

- **prospectively**, over every continuation the declaration permits, as Fork.lean does;
- **retrospectively**, over one recorded step whose target fields were not recorded.

## Getting Started

From the repository root, with Java 25 or later (the Alloy model needs only Java 21):

```shell
curl -fsSL -o se-formal-model-kit-java.jar https://github.com/structural-explainability/se-formal-model-kit-java/releases/latest/download/se-formal-model-kit-java.jar
java -jar se-formal-model-kit-java.jar check
```

## Files

| File | Purpose |
| ---- | ------- |
| [fork.refinery](fork.refinery) | Shared module: plain presentations (locus, obj, branch), warrants as assumptions, steps of the fork model, and the keep/break predicates behind each verdict. |
| [observed_fork.problem](observed_fork.problem) | Retrospective: one recorded step p -> q; q's locus and object unrecorded. |
| [declared_fork.problem](declared_fork.problem) | Prospective: p and every presentation on the other branch; every warranted branch-changing pair is a step. |

## Interpretation

| Class or relation | Meaning |
| ----------------- | ------- |
| `Presentation` | A plain-referent presentation (`SEIR.DEF.FORK_PRESENTATION`). |
| `step` | A step of the fork model: it changes branch and satisfies every assumed warrant (`SEIR.DEF.FORK_MODEL`). |
| `colocatedAssumed()` and the others | Which warrants are assumed; none assumed is `NoWarrant`. |
| `someLocusKept()`, `someLocusMoved()` | Some step keeps, or moves, the locus. |
| `someObjKept()`, `someObjChanged()` | Some step keeps, or changes, the object. |

A basis's verdict is **neu** when some step keeps its invariant and none breaks it,
**brk** when some breaks it and none keeps it, and **mix** when both occur.

## Findings

**Theoretical finding.**
Fork.lean's `mix` is heterogeneity across the steps of one fork model.
Over the continuations a declaration permits, that is the right prospective reading:
without a warrant, some permitted continuations keep the locus and some move it.
For one recorded step it cannot occur, since a single step either keeps the locus or moves it.
When the step's target was not recorded, the verdict is **unknown**:
neu in some completions and brk in others.
The theory's verdict vocabulary has no term for that, and `mix` is not it.

**Computational evidence.**
All 16 tasks were observed as predicted, with expected outcomes written before the first run.

| Warrants | Declared fork (prospective) | Recorded step (retrospective) |
| -------- | --------------------------- | ----------------------------- |
| none | locus mix, object mix (`SEIR.THM.FORK_LOCUS_MIX_WITHOUT_WARRANT`, `..._OBJECT_MIX_...`) | each verdict neu or brk depending on the unrecorded field; mix `unsatisfiable`; 4 completions |
| Colocated | locus neu, object mix | locus neu (`SEIR.THM.FORK_LOCUS_NEU_OF_COLOCATED`) |
| Colocated, FreshObject | locus neu, object brk | |
| Colocated, SameObject | locus neu, object neu | |
| FreshObject | | object brk (`SEIR.THM.FORK_OBJECT_BRK_OF_FRESH`) |
| SameObject | | object neu (`SEIR.THM.FORK_OBJECT_NEU_OF_SAME`) |
| FreshObject and SameObject | no steps at all: nothing to judge | `unsatisfiable` with the recorded step |

The prospective column reproduces the derived verdicts in Fork.lean's header.
Bounded evidence on small closed carriers, not proof.

**Consequence.**
The definitions transfer to both readings unchanged; what differs is the domain of steps.
But a no-warrant `mix` must not be read as "we do not know":
prospectively it says permitted continuations differ;
retrospectively the corresponding situation is a definite but unknown verdict.
Incompatible warrants also behave differently:
they empty a declared fork model, and they contradict a recorded step.

## Limitations

- Closed carriers: two loci, two objects, two branches; one origin presentation.
  Results are the generator's report, not proofs. Lean remains authoritative.
- Only the BF fork and the locus and object bases are modeled;
  the transformation matrix and the other regimes are covered by the Alloy model.
- The declared fork includes reverse steps back to the origin, as `SEIR.DEF.FORK_MODEL` does;
  verdicts are unchanged by them here.

## Open Questions

1. **A verdict for missing evidence.** Should the regime vocabulary distinguish
   "unknown for this recorded step" from `mix`? Audits of recorded transformations
   would need it; the current theory is stated for declared transformations.
2. **Empty fork models.** With incompatible warrants a declared fork has no steps,
   so every basis's verdict is vacuous. Whether that case should be excluded or named
   (`SE.IdentityRegimes.Model.Fork` has `applicable_of_instance`) is for review.
