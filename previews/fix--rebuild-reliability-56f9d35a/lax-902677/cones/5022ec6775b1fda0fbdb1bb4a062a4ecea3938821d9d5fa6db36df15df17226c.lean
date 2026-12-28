-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Data.ZMod.Basic

-- Lax902677.Labels
section
namespace Lax902677.Labels

variable {V A : Type*}

def colour [AddCommMagma A] (f : V → A) : Sym2 V → A :=
  Sym2.lift ⟨fun u v => f u + f v, fun u v => add_comm (f u) (f v)⟩

def distinct [AddCommMagma A] (G : SimpleGraph V) (f : V → A) : Prop :=
  Set.InjOn (colour f) G.edgeSet

def leafAt (G : SimpleGraph V) (v r : V) : Prop :=
  G.Adj v r ∧ ∀ w, G.Adj v w → w = r

noncomputable def leaves (G : SimpleGraph V) (r : V) : ℕ :=
  {v | leafAt G v r}.ncard

def rainbow {n : ℕ} (G : SimpleGraph (Fin n)) : Prop :=
  ∃ f : Fin n → ZMod n, Function.Bijective f ∧ distinct G f

end Lax902677.Labels
end

-- Lax902677.Skeleton
section
namespace Lax902677.Skeleton

open Labels Finset

open scoped Classical

noncomputable section

def δ : ℝ := 1 / 10 ^ (9 : ℕ)

variable {n : ℕ}

def internalCount (G : SimpleGraph (Fin n)) : ℕ :=
  (univ \ univ.biUnion (fun r => univ.filter fun v => leafAt G v r)).card

end

end Lax902677.Skeleton
end

-- Lax902677.Spread
section
namespace Lax902677.Spread

open Labels Skeleton

noncomputable section

def scale (n : ℕ) : ℝ := (n : ℝ) ^ (δ / 100)

def ranking {n : ℕ} (G : SimpleGraph (Fin n)) : List (Fin n) :=
  (Finset.univ : Finset (Fin n)).toList.mergeSort
    (fun u v => decide (leaves G v ≤ leaves G u))

def quota {n : ℕ} (G : SimpleGraph (Fin n)) (j : ℕ) : ℕ :=
  if h : j < (ranking G).length then leaves G ((ranking G)[j]'h) else 0

axiom spread_leaves :
    ∃ K N : ℕ, ∀ n ≥ N, ∀ G : SimpleGraph (Fin n), G.IsTree →
      (internalCount G : ℝ) ≤ (n : ℝ) / scale n ^ (100 : ℕ) →
      (∃ j ≥ K, (n : ℝ) / scale n ≤ ((j + 1 : ℕ) : ℝ) * quota G j) →
      rainbow G

end

end Lax902677.Spread
end
