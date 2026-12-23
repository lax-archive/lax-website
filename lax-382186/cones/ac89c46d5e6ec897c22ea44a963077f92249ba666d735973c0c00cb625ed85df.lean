-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Finprod
import Mathlib.Algebra.Module.Defs
import Mathlib.Data.Nat.Factorial.Basic
import Mathlib.Data.Setoid.Basic
import Mathlib.SetTheory.Cardinal.Finite

-- Lax382186.PartitionInversion
section
namespace Lax382186.PartitionInversion

/-- Every map factors uniquely as the quotient map of a partition followed by
an injective map. -/
axiom sum_eq_sum_injective {A I M : Type} [Finite A] [Finite I] [AddCommGroup M]
    (p : (A → I) → M) :
    ∑ᶠ h : A → I, p h =
      ∑ᶠ π : Setoid A, ∑ᶠ (h : Quotient π → I) (_ : Function.Injective h),
        p (h ∘ Quotient.mk π)

end Lax382186.PartitionInversion
end
