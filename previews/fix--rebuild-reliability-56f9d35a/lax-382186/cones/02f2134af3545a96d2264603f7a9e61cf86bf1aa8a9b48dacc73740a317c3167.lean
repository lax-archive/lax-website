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

end Lax382186.SemiringProperties
end

-- Lax382186.PropertyIndependence
section
namespace Lax382186.PropertyIndependence

open Lax382186.SemiringProperties

/-- Some semiring is torsion-free but not cancellative. -/
axiom exists_torsionFree_not_cancellative :
    ∃ (S : Type) (_ : CommSemiring S) (_ : Nontrivial S),
      TorsionFree S ∧ ¬ Cancellative S

end Lax382186.PropertyIndependence
end
