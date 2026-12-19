/-
Copyright (c) 2026 Denise M. Case. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Denise M. Case
-/
module

import all SE.IdentityRegimes.Transform.Core

public import SE.IdentityRegimes.Transform.Core

set_option autoImplicit false

/-!
File: SE/IdentityRegimes/Transform/Discrimination.lean

Purpose:
Which transformations are needed to tell the nine regime profiles apart.

A set `S` of transformations separates at a level when every pair of profiles
distinct at that level differs on some transformation in `S`.

- Row level (`RowSeparating`): two profiles differ in some cell of the
  canonical matrix. The nine rows are pairwise distinct (`noncollapse_all_pairs`).
- Identity level (`IdentitySeparating`): two profiles have different preserving
  sets. By `identityNonCollapsing_free_iff` this is exactly when they generate
  different identity relations on free dynamics. The preserving sets form seven
  classes, since OBL ~ NOR-C and CTX-S ~ NOR-S.

Results:
  - Every row-separating set contains BF and SE (`rowSeparating_needs_BF_SE`);
    no set of three transformations separates the rows
    (`not_rowSeparating_three`); {BF, SE, RC, RF} and {BF, SE, RC, AD} do
    (`rowSeparating_BF_SE_RC_RF`, `rowSeparating_BF_SE_RC_AD`).
  - Every identity-separating set contains BF, SE, and AD
    (`identitySeparating_needs_BF_SE_AD`); no set of three transformations
    separates the preserving sets (`not_identitySeparating_three`);
    {BF, SE, AD} with any of AN, PV, or RC does.
  - Neither level implies the other (`rowSeparating_not_identitySeparating`,
    `identitySeparating_not_rowSeparating`). A row distinction can rest on
    the difference between BRK and IGN, which preserving sets do not see.

The Alloy model `discriminating_transformations.als` checks, over every set of
transformations, that these are the only four-element separating sets.

Scope: the canonical matrix, with the N/A to IGN convention of Transform/Core.lean.
-/

namespace SE.IdentityRegimes

public section

-- RR.DEFINES: SEIR.DEF.ROW_SEPARATING
/-- `S` separates the classification rows: every two distinct profiles differ
    in the matrix on some transformation in `S`. -/
@[expose] def RowSeparating (S : Transformation → Prop) : Prop :=
  ∀ p q : Regime, p ≠ q → ∃ t, S t ∧ classificationMatrix p t ≠ classificationMatrix q t

-- RR.DEFINES: SEIR.DEF.PRS_CELL
/-- Whether the matrix classifies `t` as preserving under `p`. -/
@[expose] def prsCell (p : Regime) (t : Transformation) : Bool :=
  decide (classificationMatrix p t = .prs)

-- RR.DEFINES: SEIR.DEF.IDENTITY_SEPARATING
/-- `S` separates the preserving sets: every two profiles with different
    preserving sets differ in preservation on some transformation in `S`. -/
@[expose] def IdentitySeparating (S : Transformation → Prop) : Prop :=
  ∀ p q : Regime, (∃ t, prsCell p t ≠ prsCell q t) →
    ∃ t, S t ∧ prsCell p t ≠ prsCell q t

-- RR.DEFINES: SEIR.THM.NOT_ROW_SEPARATING_OF_AGREE
/-- A pair of distinct profiles that agree on all of `S` defeats row separation. -/
theorem not_rowSeparating_of_agree {S : Transformation → Prop} (p q : Regime)
    (hpq : p ≠ q) (h : ∀ t, S t → classificationMatrix p t = classificationMatrix q t) :
    ¬ RowSeparating S := fun hS =>
  let ⟨t, ht, hne⟩ := hS p q hpq
  hne (h t ht)

-- RR.DEFINES: SEIR.THM.NOT_IDENTITY_SEPARATING_OF_AGREE
/-- A pair with different preserving sets that agree in preservation on all of
    `S` defeats identity separation. -/
theorem not_identitySeparating_of_agree {S : Transformation → Prop} (p q : Regime)
    (hpq : ∃ t, prsCell p t ≠ prsCell q t) (h : ∀ t, S t → prsCell p t = prsCell q t) :
    ¬ IdentitySeparating S := fun hS =>
  let ⟨t, ht, hne⟩ := hS p q hpq
  hne (h t ht)

-- RR.DEFINES: SEIR.THM.ROW_SEPARATING_NEEDS_BF_SE
/-- Every row-separating set contains BF and SE: OBL and NOR-C differ only at
    BF, and ENR-I and NOR-C differ only at SE. -/
theorem rowSeparating_needs_BF_SE {S : Transformation → Prop} (h : RowSeparating S) :
    S .BF ∧ S .SE := by
  constructor
  · obtain ⟨t, ht, hne⟩ := h .OBL .NOR_C (by decide)
    cases t <;> first | exact ht | exact absurd hne (by decide)
  · obtain ⟨t, ht, hne⟩ := h .ENR_I .NOR_C (by decide)
    cases t <;> first | exact ht | exact absurd hne (by decide)

-- RR.DEFINES: SEIR.THM.ROW_SEPARATING_BF_SE_RC_RF
/-- {BF, SE, RC, RF} separates the rows. -/
theorem rowSeparating_BF_SE_RC_RF :
    RowSeparating (fun t => t = .BF ∨ t = .SE ∨ t = .RC ∨ t = .RF) := by
  intro p q h
  cases p <;> cases q <;> simp at h <;>
    first
    | exact ⟨.BF, by simp, by decide⟩
    | exact ⟨.SE, by simp, by decide⟩
    | exact ⟨.RC, by simp, by decide⟩
    | exact ⟨.RF, by simp, by decide⟩

-- RR.DEFINES: SEIR.THM.ROW_SEPARATING_BF_SE_RC_AD
/-- {BF, SE, RC, AD} separates the rows. -/
theorem rowSeparating_BF_SE_RC_AD :
    RowSeparating (fun t => t = .BF ∨ t = .SE ∨ t = .RC ∨ t = .AD) := by
  intro p q h
  cases p <;> cases q <;> simp at h <;>
    first
    | exact ⟨.BF, by simp, by decide⟩
    | exact ⟨.SE, by simp, by decide⟩
    | exact ⟨.RC, by simp, by decide⟩
    | exact ⟨.AD, by simp, by decide⟩

-- RR.DEFINES: SEIR.THM.NOT_ROW_SEPARATING_THREE
/-- No set of at most three transformations separates the rows. -/
theorem not_rowSeparating_three (a b c : Transformation) :
    ¬ RowSeparating (fun t => t = a ∨ t = b ∨ t = c) := by
  intro h
  obtain ⟨hBF, hSE⟩ := rowSeparating_needs_BF_SE h
  revert h
  cases a <;> cases b <;> cases c <;>
    first
    | (simp at hBF; done)
    | (simp at hSE; done)
    | (refine not_rowSeparating_of_agree .CTX_S .NOR_C (by decide) ?_
       intro t ht; rcases ht with rfl | rfl | rfl <;> decide)
    | (refine not_rowSeparating_of_agree .CTX_S .NOR_S (by decide) ?_
       intro t ht; rcases ht with rfl | rfl | rfl <;> decide)
    | (refine not_rowSeparating_of_agree .NOR_C .NOR_S (by decide) ?_
       intro t ht; rcases ht with rfl | rfl | rfl <;> decide)

-- RR.DEFINES: SEIR.THM.IDENTITY_SEPARATING_NEEDS_BF_SE_AD
/-- Every identity-separating set contains BF, SE, and AD: the preserving sets
    of ENR-L and ENR-I differ only at BF, of OBL and ENR-I only at SE, and of
    OCC and ENR-I only at AD. -/
theorem identitySeparating_needs_BF_SE_AD {S : Transformation → Prop}
    (h : IdentitySeparating S) : S .BF ∧ S .SE ∧ S .AD := by
  refine ⟨?_, ?_, ?_⟩
  · obtain ⟨t, ht, hne⟩ := h .ENR_L .ENR_I ⟨.BF, by decide⟩
    cases t <;> first | exact ht | exact absurd hne (by decide)
  · obtain ⟨t, ht, hne⟩ := h .OBL .ENR_I ⟨.SE, by decide⟩
    cases t <;> first | exact ht | exact absurd hne (by decide)
  · obtain ⟨t, ht, hne⟩ := h .OCC .ENR_I ⟨.AD, by decide⟩
    cases t <;> first | exact ht | exact absurd hne (by decide)

-- RR.DEFINES: SEIR.THM.IDENTITY_SEPARATING_BF_SE_AD_OF
/-- {BF, SE, AD} together with any of AN, PV, or RC separates the preserving sets. -/
theorem identitySeparating_BF_SE_AD_of (x : Transformation)
    (hx : x = .AN ∨ x = .PV ∨ x = .RC) :
    IdentitySeparating (fun t => t = .BF ∨ t = .SE ∨ t = .AD ∨ t = x) := by
  intro p q hd
  rcases hx with rfl | rfl | rfl <;>
    cases p <;> cases q <;>
    first
    | exact ⟨.BF, by simp, by decide⟩
    | exact ⟨.SE, by simp, by decide⟩
    | exact ⟨.AD, by simp, by decide⟩
    | exact ⟨_, Or.inr (Or.inr (Or.inr rfl)), by decide⟩
    | (obtain ⟨t, ht⟩ := hd; cases t <;> exact absurd ht (by decide))

-- RR.DEFINES: SEIR.THM.NOT_IDENTITY_SEPARATING_THREE
/-- No set of at most three transformations separates the preserving sets. -/
theorem not_identitySeparating_three (a b c : Transformation) :
    ¬ IdentitySeparating (fun t => t = a ∨ t = b ∨ t = c) := by
  intro h
  obtain ⟨hBF, hSE, hAD⟩ := identitySeparating_needs_BF_SE_AD h
  revert h
  cases a <;> cases b <;> cases c <;>
    first
    | (simp at hBF; done)
    | (simp at hSE; done)
    | (simp at hAD; done)
    | (refine not_identitySeparating_of_agree .REC .CTX_E ⟨.AN, by decide⟩ ?_
       intro t ht; rcases ht with rfl | rfl | rfl <;> decide)

-- RR.DEFINES: SEIR.THM.ROW_SEPARATING_NOT_IDENTITY_SEPARATING
/-- A row-separating set need not separate the preserving sets: {BF, SE, RC, RF}
    tells OCC from ENR-I only by BF, where OCC is IGN and ENR-I is BRK, and
    neither preserves. -/
theorem rowSeparating_not_identitySeparating :
    ¬ IdentitySeparating (fun t => t = .BF ∨ t = .SE ∨ t = .RC ∨ t = .RF) :=
  not_identitySeparating_of_agree .OCC .ENR_I ⟨.AD, by decide⟩
    (by intro t ht; rcases ht with rfl | rfl | rfl | rfl <;> decide)

-- RR.DEFINES: SEIR.THM.IDENTITY_SEPARATING_NOT_ROW_SEPARATING
/-- An identity-separating set need not separate the rows: {BF, SE, AD, AN}
    does not tell CTX-S from NOR-S, whose preserving sets are equal. -/
theorem identitySeparating_not_rowSeparating :
    ¬ RowSeparating (fun t => t = .BF ∨ t = .SE ∨ t = .AD ∨ t = .AN) :=
  not_rowSeparating_of_agree .CTX_S .NOR_S (by decide)
    (by intro t ht; rcases ht with rfl | rfl | rfl | rfl <;> decide)

end

end SE.IdentityRegimes
