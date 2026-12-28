-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Multiset.Basic
import Mathlib.Algebra.Ring.Defs

-- Lax382186.SemiringProperties
section
namespace Lax382186.SemiringProperties

variable (S : Type) [CommSemiring S]

/-- The additive monoid of `S` is cancellative. -/
def Cancellative : Prop :=
  ∀ a b c : S, a + c = b + c → a = b

/-- The additive monoid of `S` is torsion-free. -/
def TorsionFree : Prop :=
  ∀ (n : ℕ) (a b : S), 0 < n → n • a = n • b → a = b

/-- The multiset power sum property: any two distinct finite multisets of
elements of `S` differ in the sum of their `k`-th powers for some `k`. -/
def MultisetPowerSumProperty : Prop :=
  ∀ A B : Multiset S, A ≠ B → ∃ k : ℕ, (A.map (· ^ k)).sum ≠ (B.map (· ^ k)).sum

end Lax382186.SemiringProperties
end

-- Lax382186.TwoElementWitness
section
namespace Lax382186.TwoElementWitness

open Lax382186.SemiringProperties

/-- The failure of the multiset power sum property is witnessed by two
multisets of two non-zero elements each. -/
axiom exists_witness {S : Type} [CommSemiring S] [Nontrivial S]
    (hc : Cancellative S) (ht : TorsionFree S) (h : ¬ MultisetPowerSumProperty S) :
    ∃ x₁ x₂ y₁ y₂ : S, x₁ ≠ 0 ∧ x₂ ≠ 0 ∧ y₁ ≠ 0 ∧ y₂ ≠ 0 ∧
      ({x₁, x₂} : Multiset S) ≠ {y₁, y₂} ∧
      ∀ k : ℕ, 1 ≤ k → x₁ ^ k + x₂ ^ k = y₁ ^ k + y₂ ^ k

end Lax382186.TwoElementWitness
end
