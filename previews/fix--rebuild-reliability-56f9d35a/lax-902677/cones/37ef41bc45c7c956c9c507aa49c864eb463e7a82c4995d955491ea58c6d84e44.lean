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

-- Lax902677.Dense
section
namespace Lax902677.Dense

open Labels Skeleton

axiom large_skeleton :
    ∃ N : ℕ, ∀ n ≥ N, ∀ G : SimpleGraph (Fin n), G.IsTree →
      (n : ℝ) ^ (1 - δ) ≤ (internalCount G : ℝ) → rainbow G

end Lax902677.Dense
end
