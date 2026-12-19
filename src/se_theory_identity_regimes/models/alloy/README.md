# Alloy Models

Executable models for exploring the formal theory of identity regimes,
using the [Alloy Analyzer](https://alloytools.org/).

The models are run and checked by
[se-formal-model-kit-java](https://github.com/structural-explainability/se-formal-model-kit-java).
This folder holds models, scenarios, expected outcomes,
and one generator for matrix data; it contains no runner or fetch code.
For a general introduction to Alloy,
see the [SE Alloy guide](https://github.com/structural-explainability/.github/blob/main/docs/en/tools/models/alloy.md).

## Getting Started

From the repository root, with Java 21 or later:

```shell
curl -fsSL -o se-formal-model-kit-java.jar https://github.com/structural-explainability/se-formal-model-kit-java/releases/latest/download/se-formal-model-kit-java.jar
java -jar se-formal-model-kit-java.jar check
```

The jar is git-ignored.

## Models

| File | Purpose |
| ---- | ------- |
| [discriminating_transformations.als](discriminating_transformations.als) | Which sets of transformations tell the nine regime profiles apart, by classification row and by identity relation. |
| [generate_matrix.py](generate_matrix.py) | Writes the matrix block of `discriminating_transformations.als` from `SE/IdentityRegimes/Transform/Core.lean`. |

| Scenario | Model | Expected |
| -------- | ----- | -------- |
| [discriminating_transformations.toml](scenarios/discriminating_transformations.toml) | `discriminating_transformations.als` | Four transformations are needed at each level; the minimum sets differ between levels, and neither level's separation implies the other's. |

## Discriminating Transformations

`noncollapse_all_pairs` shows the nine classification rows are pairwise distinct,
using six transformations as witnesses.
`PersistenceBridge.lean` shows that the rows generate only seven identity relations,
since OBL ~ NOR-C and CTX-S ~ NOR-S have equal preserving sets.
The model asks which sets of transformations suffice to tell the profiles apart
at each level:

- **row level**: every two profiles differ in some matrix cell on the set;
- **identity level**: every two profiles with different preserving sets
  differ in preservation on the set.

The checks quantify over every set of the 10 transformations,
so within this encoding they are exhaustive.

Results (predicted by hand from the matrix before the first run):

| | Row level | Identity level |
| --- | --- | --- |
| Smallest separating set | 4 transformations | 4 transformations |
| Minimum sets | {BF, SE, RC, RF}, {BF, SE, RC, AD} | {BF, SE, AD} with one of AN, PV, RC |
| In every separating set | BF, SE | BF, SE, AD |

- Two of the six witnesses in the proof of `noncollapse_all_pairs` are redundant.
- Neither level implies the other.
  {BF, SE, RC, RF} separates the rows but not the preserving sets:
  it tells OCC from ENR-I only by BF, where OCC is IGN and ENR-I is BRK,
  and preservation does not see that difference.
  {BF, SE, AD, AN} separates the preserving sets but not CTX-S from NOR-S.
- Each transformation forced at a level is forced by one pair of profiles
  that differ there and nowhere else:
  BF by OBL and NOR-C (rows) and by ENR-L and ENR-I (identity);
  SE by ENR-I and NOR-C (rows) and by OBL and ENR-I (identity);
  AD by OCC and ENR-I (identity).
  These pairs are where the matrix is most fragile:
  revising one of those cells would merge two profiles at that level.

**Proved in Lean** (`SE.IdentityRegimes.Transform.Discrimination`):
the forced transformations, that the listed sets separate,
that no set of three separates at either level,
and that neither level implies the other.
**Alloy only**: that the listed four-element sets are the only ones.

## Regenerating the Matrix Block

After the canonical matrix changes:

```shell
uv run python src/se_theory_identity_regimes/models/alloy/generate_matrix.py
```

It prints the matrix block to paste into `discriminating_transformations.als`.

## Limitations

- The canonical matrix of `Transform/Core.lean`, with its N/A to IGN convention.
  The derived matrix (`Reference/DerivedMatrix.lean`) is not modeled;
  the planned reconciliation of the two may change these results.
- Identity separation compares preserving sets,
  which determine the generated identity relation on free dynamics
  (`identityNonCollapsing_free_iff`); on other dynamics fewer distinctions may survive.
- The matrix block is pasted, not read at run time;
  it must be regenerated when the matrix changes.
- Outcomes hold for the model as written; they are evidence, not proof.
  Lean remains authoritative.
