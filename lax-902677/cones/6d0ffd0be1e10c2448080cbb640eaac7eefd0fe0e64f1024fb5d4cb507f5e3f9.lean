-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Data.ZMod.Basic
import Mathlib.Topology.Instances.Real.Lemmas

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

-- Lax902677.Hubs
section
namespace Lax902677.Hubs

open Filter Labels

open scoped Topology

axiom hub_completion :
    ∀ (n : ℕ → ℕ) (G : ∀ i, SimpleGraph (Fin (n i))),
      Tendsto n atTop atTop → (∀ i, (G i).IsTree) →
      ∀ (k : ℕ), 0 < k → ∀ (v : ∀ i, Fin k ↪ Fin (n i)) (a : Fin k → ℝ),
      (∀ j, 0 < a j) →
      (∀ j, Tendsto (fun i => (leaves (G i) (v i j) : ℝ) / n i) atTop (𝓝 (a j))) →
      (∀ j, Tendsto (fun i =>
        ((n i : ℝ) - ∑ l : Fin k, (leaves (G i) (v i l) : ℝ)) /
          (leaves (G i) (v i j) : ℝ)) atTop (𝓝 0)) →
      (∀ j, Tendsto (fun i => (n i : ℝ) - 1 - leaves (G i) (v i j)) atTop atTop) →
      ∀ᶠ i in atTop, rainbow (G i)

end Lax902677.Hubs
end
