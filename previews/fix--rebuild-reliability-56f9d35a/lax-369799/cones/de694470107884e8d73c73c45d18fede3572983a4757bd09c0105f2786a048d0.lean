-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation
import Mathlib.SetTheory.Cardinal.Finite

-- Lax369799.VariableCompression
section
namespace Lax369799.VariableCompression

axiom compress {V : Type} [Finite V] {m n : ℕ} (σ : Fin m → Fin n) (observe : Fin m → V) :
    ∃ (m' : ℕ) (τ : Fin m → Fin m') (sectionMap : Fin m' → Fin m),
      (∀ j, τ (sectionMap j) = j) ∧
      (∀ i, σ (sectionMap (τ i)) = σ i) ∧
      (∀ i, observe (sectionMap (τ i)) = observe i) ∧
      (∀ j, Nat.card {i // σ (sectionMap i) = j} ≤ Nat.card V)

end Lax369799.VariableCompression
end
