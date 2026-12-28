-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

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

end Lax902677.Labels
end

-- Lax902677.RootLabels
section
namespace Lax902677.RootLabels

open Labels

def good {V : Type} (G : SimpleGraph V) (r : V) (f : V → ℤ) : Prop :=
  f r = 0 ∧
  (∀ u v, f u = f v → u = v ∨ f u = 0) ∧
  (∀ u v, u ≠ r → v ≠ r → f u = 0 → f v = 0 → u = v) ∧
  distinct G f ∧ Set.MapsTo (colour f) G.edgeSet (Set.range f)

end Lax902677.RootLabels
end

-- Lax902677.BelowRoot
section
namespace Lax902677.BelowRoot

open Labels RootLabels

def continuing {V : Type} (G : SimpleGraph V) (r : V) : Set V :=
  {v | G.Adj v r ∧ ¬ leafAt G v r}

axiom two_below_root :
    ∀ (V : Type) [Finite V] (G : SimpleGraph V), G.IsTree →
      ∀ r p (h : leafAt G r p),
        (continuing (G.induce {v | v ≠ r}) ⟨p, h.1.ne.symm⟩).ncard = 2 →
        ∃ f, good G r f

end Lax902677.BelowRoot
end
