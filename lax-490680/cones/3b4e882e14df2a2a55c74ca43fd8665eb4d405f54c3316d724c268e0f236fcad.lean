-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Real.Basic

-- Lax490680.Seed
section
namespace Lax490680.Seed

open Finset

def Flexible {q : ℕ} (G : SimpleGraph (Fin q)) (C : Finset (Fin q)) (h s : ℕ) : Prop :=
  (∀ A : Finset (Fin q), G.IsIndepSet A → Disjoint A C → A.card < s) ∧
  (∀ D : Finset (Fin q), D.card ≤ h →
    ∃ A : Finset (Fin q), G.IsIndepSet A ∧ A.card = s ∧ Disjoint A D) ∧
  (∀ D : Finset (Fin q), D.card ≤ h →
    ∃ A : Finset (Fin q), G.IsIndepSet A ∧ A.card + 1 = s ∧ Disjoint A D ∧ Disjoint A C)

axiom seed (h : ℕ) (large : 1024 ≤ h) :
    ∃ (q s : ℕ) (G : SimpleGraph (Fin q)) (C : Finset (Fin q)),
      Flexible G C h s ∧ G.indepNum = s ∧ C.card = h+1 ∧
      4 ≤ q ∧ q ≤ h^10 ∧ 4*q^4 ≤ 2^h ∧ 2*s ≤ q ∧ h*q ≤ 2*(h+3)*s

end Lax490680.Seed
end
