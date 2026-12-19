/-
Copyright (c) 2026 Denise M. Case. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Denise M. Case
-/
module

public import SE.IdentityRegimes.Transform.Discrimination

set_option autoImplicit false

/-!
# Discrimination Checks

The six transformations used in the proof of `noncollapse_all_pairs`
separate the rows, but two of them are redundant: a minimum set has four.
-/

namespace SETest.IdentityRegimes.Discrimination

open SE.IdentityRegimes

/-- The six columns of the `noncollapse_all_pairs` proof separate the rows. -/
theorem proof_columns_rowSeparating :
    RowSeparating (fun t => t = .BF ∨ t = .AD ∨ t = .RF ∨ t = .SE ∨ t = .AN ∨ t = .RC) := by
  intro p q h
  obtain ⟨t, ht, hne⟩ := rowSeparating_BF_SE_RC_AD p q h
  refine ⟨t, ?_, hne⟩
  rcases ht with rfl | rfl | rfl | rfl <;> simp

/-- Every row-separating set has a transformation outside {BF, SE}. -/
example : ¬ RowSeparating (fun t => t = .BF ∨ t = .SE ∨ t = .BF) :=
  not_rowSeparating_three .BF .SE .BF

/-- RC is one choice for the fourth identity-separating transformation. -/
example : IdentitySeparating (fun t => t = .BF ∨ t = .SE ∨ t = .AD ∨ t = .RC) :=
  identitySeparating_BF_SE_AD_of .RC (Or.inr (Or.inr rfl))

end SETest.IdentityRegimes.Discrimination
