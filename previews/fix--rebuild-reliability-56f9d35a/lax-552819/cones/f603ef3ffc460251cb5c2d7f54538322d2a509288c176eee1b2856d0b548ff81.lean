-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Topology.UnitInterval

-- Lax552819.LocalColorings
section
namespace Lax552819.LocalColorings

variable {V : Type} {r : ℕ}

def Proper (F : SimpleGraph V) (S : Set V) (a : V → Fin r) : Prop :=
  ∀ u ∈ S, ∀ v ∈ S, F.Adj u v → a u ≠ a v

/-- Values outside the domain are irrelevant. Different labels must
differ on the domain. -/
def Valid (F : SimpleGraph V) (S : Set V) (P : Finset (V → Fin r)) : Prop :=
  (∀ a ∈ P, Proper F S a) ∧
  (∀ a ∈ P, ∀ b ∈ P, S.EqOn a b → a = b)

/-- The endpoints choose the first new vertex in opposite orders. -/
structure Interpolation (S : Set V) (P : Finset (V → Fin r))
    (choice : (V → Fin r) → V → Fin r) (u v : V) where
  lists : unitInterval → Finset (V → Fin r)
  closed : ∀ a, IsClosed {t | a ∈ lists t}
  covers : ∀ t, ∀ a ∈ P, ∃ e ∈ lists t, S.EqOn a e
  left : ∀ a ∈ P, ∃ e ∈ lists 0, S.EqOn a e ∧ e u = choice a u
  right : ∀ a ∈ P, ∃ e ∈ lists 1, S.EqOn a e ∧ e v = choice a v

/-- Each level adds 2 previously absent vertices. The choice for a
single new vertex is made independently of the second vertex. -/
def Extensions (F : SimpleGraph V) (b : ℕ) :
    ℕ → Set V → Finset (V → Fin r) → Prop
  | 0, S, P => Valid F S P ∧ P.card ≤ b
  | n + 1, S, P => Valid F S P ∧ P.card ≤ b ∧
      ∃ choice : (V → Fin r) → V → Fin r,
        (∀ a ∈ P, S.EqOn a (choice a) ∧
          ∀ u, Proper F (insert u S) (choice a)) ∧
        ∀ u ∉ S, ∀ v ∉ S, u ≠ v →
          ∃ path : Interpolation S P choice u v,
            ∀ t, Extensions F b n (insert u (insert v S)) (path.lists t)

def Colorable (F : SimpleGraph V) (r : ℕ) : Prop :=
  ∃ a : V → Fin r, ∀ u v, F.Adj u v → a u ≠ a v

axiom global_coloring {V : Type} [Fintype V] (F : SimpleGraph V) (r b : ℕ)
    (P : Finset (V → Fin r)) (start : P.Nonempty)
    (tree : Extensions F b b ∅ P) : Colorable F r

end Lax552819.LocalColorings
end
