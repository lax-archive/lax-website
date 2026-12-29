-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Real.Basic

-- Lax490680.Transversal
section
namespace Lax490680.Transversal

/-- The order of the quantifiers allows the independent set to depend on the set to avoid. -/
def HitsMax {V : Type*} [Fintype V] (G : SimpleGraph V) (P : Finset V) : Prop :=
  ∀ I : Finset V, G.IsIndepSet (↑I : Set V) → I.card = G.indepNum → ¬ Disjoint I P

end Lax490680.Transversal
end

-- Lax490680.Uniform
section
namespace Lax490680.Uniform

open Finset

open scoped Classical

noncomputable section

def flag (P : Prop) : ℝ := if P then 1 else 0

def chance {Ω : Type} [Fintype Ω] (F : Ω → Prop) : ℝ :=
  (∑ x, flag (F x)) / Fintype.card Ω

abbrev risk (e : ℕ) : ℝ := ((1:ℝ)/2)^e

end

end Lax490680.Uniform
end

-- Lax490680.Survival
section
namespace Lax490680.Survival

open Lax490680.Transversal Lax490680.Uniform

axiom survive {V Ω A : Type} [Fintype V] [Fintype Ω] [DecidableEq A]
    {G : SimpleGraph V} {k e r : ℕ} {h : ℝ} (block : V → A)
    (erased : Ω → Finset A) (bad : Ω → Prop)
    (rare : chance bad ≤ risk e)
    (cover : ∀ W : Finset A, (W.card : ℝ) < h →
      risk r ^ W.card ≤ chance (fun x => W ⊆ erased x))
    (score : r * h ≤ e) (hr : 0 < r) (hh : 0 < h)
    (lift : ∀ x, ¬bad x → ∃ I : Finset V, G.IsIndepSet (↑I : Set V) ∧ I.card = k ∧
      ∀ v ∈ I, block v ∉ erased x)
    (cap : G.indepNum ≤ k) :
    G.indepNum = k ∧ ∀ P, HitsMax G P → h ≤ P.card

end Lax490680.Survival
end
