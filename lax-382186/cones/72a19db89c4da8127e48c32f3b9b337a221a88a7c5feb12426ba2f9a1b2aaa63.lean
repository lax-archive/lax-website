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

-- Lax382186.TrioCounterexample
section
namespace Lax382186.TrioCounterexample

open Lax382186.SemiringProperties

/-- Some semiring is cancellative and torsion-free without the multiset
power sum property. -/
axiom exists_not_powerSumProperty :
    ∃ (S : Type) (_ : CommSemiring S) (_ : Nontrivial S),
      Cancellative S ∧ TorsionFree S ∧ ¬ MultisetPowerSumProperty S

end Lax382186.TrioCounterexample
end
