-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Real.Basic

-- Lax490680.Filling
section
namespace Lax490680.Filling

open Finset

axiom fill {A P X : Type} [Fintype A] [Fintype P] [Fintype X] {s L t : ℕ}
    (H : SimpleGraph A) (G : SimpleGraph X) (touch : X → P → A → Prop)
    (bound : H.indepNum ≤ s)
    (avoid : ∀ M : Finset A, M.card ≤ L → ∃ J : Finset A,
      H.IsIndepSet J ∧ J.card = s ∧ Disjoint J M)
    (capacity : ∀ I : Finset X, G.IsIndepSet I → ∀ w : P → A → ℕ,
      (∀ p a, w p a ≤ 4) → (∀ p, ∑ a, w p a ≤ s) →
      (∀ x ∈ I, ∀ p a, touch x p a → w p a = 0) →
      I.card + ∑ p, ∑ a, w p a ≤ t) :
    ∃ K : SimpleGraph ((P × A) ⊕ X), K.indepNum ≤ t ∧
      ∀ (I : Finset X) (U : Finset P), G.IsIndepSet I → I.card + U.card * s = t →
        (∀ p ∈ U, ∃ M : Finset A, M.card ≤ L ∧ ∀ x ∈ I, ∀ a, touch x p a → a ∈ M) →
        ∃ J : Finset ((P × A) ⊕ X), K.IsIndepSet J ∧ J.card = t ∧
          ∀ v ∈ J, Sum.elim (fun pa => pa.1 ∈ U) (fun x => x ∈ I) v

end Lax490680.Filling
end
