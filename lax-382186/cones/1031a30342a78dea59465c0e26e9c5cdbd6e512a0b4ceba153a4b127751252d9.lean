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

/-- The Möbius function `μ_π = (-1)^{|A| - |A/π|} ∏_{P ∈ A/π} (|P| - 1)!` of
the partition lattice. -/
noncomputable def moebius {A : Type} (π : Setoid A) : ℤ :=
  (-1) ^ (Nat.card A - Nat.card (Quotient π)) *
    ∏ᶠ P : Quotient π, ((Nat.card {a : A // Quotient.mk π a = P} - 1).factorial : ℤ)

/-- Möbius inversion: the sum over injective maps. -/
axiom sum_injective_eq {A I M : Type} [Finite A] [Finite I] [AddCommGroup M]
    (p : (A → I) → M) :
    ∑ᶠ (h : A → I) (_ : Function.Injective h), p h =
      ∑ᶠ π : Setoid A, moebius π • ∑ᶠ h : Quotient π → I, p (h ∘ Quotient.mk π)

end Lax382186.PartitionInversion
end
