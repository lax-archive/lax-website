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

def core (G : SimpleGraph (Fin n)) : Set (Fin n) :=
  {v | ¬ (G.neighborSet v).Subsingleton}

def parents (G : SimpleGraph (Fin n)) [Fintype (core G)] : ℕ :=
  (univ.filter fun v : core G => ∃ w, leafAt G w v.val).card

end

end Lax902677.Skeleton
end

-- Lax902677.Parents
section
namespace Lax902677.Parents

open Filter Labels Skeleton

axiom rainbow_from_parents :
    ∀ᶠ n : ℕ in atTop, ∀ [NeZero n] (G : SimpleGraph (Fin n)) [DecidableRel G.Adj]
      [Fintype (core G)], G.IsTree →
      (n : ℝ) ^ (1 - δ) ≤ (Fintype.card (core G) : ℝ) →
      (n : ℝ) ^ (1 - 2 * δ) ≤ (parents G : ℝ) → rainbow G

end Lax902677.Parents
end
