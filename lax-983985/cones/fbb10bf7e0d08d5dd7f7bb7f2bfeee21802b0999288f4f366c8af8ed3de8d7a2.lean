-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Basic

-- Lax983985.Exchange
section
open Finset

open scoped Classical

noncomputable section

namespace Lax983985.Exchange

structure Closure (E : Type) where
  cl : Finset E → Finset E
  inc : ∀ A, A ⊆ cl A
  absorb : ∀ {A B}, A ⊆ cl B → cl A ⊆ cl B
  swap : ∀ {A e f}, e ∉ cl A → e ∈ cl (insert f A) → f ∈ cl (insert e A)

def spans {E : Type} (L : Closure E) (A : Finset E) := ∀ e, e ∈ L.cl A

axiom select :
    ∀ (E : Type) [Fintype E] (m Δ : ℕ) (L : Closure E)
      (N : E → Finset E) (P : Fin m → Finset E),
      (∀ {e f}, f ∈ N e → e ∈ N f) → (∀ e, e ∉ N e) →
      (∀ e, (N e).card ≤ Δ) → (∀ i, spans L (P i)) →
      (∀ i j, i ≠ j → Disjoint (P i) (P j)) → 0 < m → 2*Δ ≤ m →
      ∃ A, (∀ e ∈ A, ∀ f ∈ A, f ∉ N e) ∧ spans L A

end Lax983985.Exchange

end
end
