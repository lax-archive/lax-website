-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Real.Basic

-- Lax490680.Transversal
section
namespace Lax490680.Transversal

/-- The order of the quantifiers allows the independent set to depend on the set to avoid. -/
def HitsMax {V : Type*} [Fintype V] (G : SimpleGraph V) (P : Finset V) : Prop :=
  ∀ I : Finset V, G.IsIndepSet (↑I : Set V) → I.card = G.indepNum → ¬ Disjoint I P

end Lax490680.Transversal
end

-- Lax490680.Target
section
namespace Lax490680.Target

open Lax490680.Transversal

def Unpadded (c β : ℝ) (k : ℕ) : Prop :=
  ∃ (V : Type) (_ : Fintype V) (G : SimpleGraph V),
    c * Fintype.card V ≤ k ∧ G.indepNum = k ∧
      ∀ P, HitsMax G P → β * Fintype.card V ≤ (P.card : ℝ)

end Lax490680.Target
end

-- Lax490680.Padding
section
namespace Lax490680.Padding

open Lax490680.Transversal Lax490680.Target

axiom pad {c β : ℝ} {k N : ℕ} (a : Unpadded c β k) (hc : 0 < c) (hb : 0 ≤ β)
    (hk : 1 ≤ k) (room : (k : ℝ) ≤ c*N) :
    ∃ (V : Type) (_ : Fintype V) (G : SimpleGraph V),
      Fintype.card V = N ∧ G.indepNum = k ∧ ∀ P, HitsMax G P → β/2*N ≤ P.card

end Lax490680.Padding
end
