-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.SetTheory.Cardinal.Finite

-- Lax956329.PermutationCovers
section
namespace Lax956329.PermutationCovers

/-- The usual local criterion for a uniform finite graph cover. -/
structure IsCover {V W : Type} (G : SimpleGraph V) (H : SimpleGraph W)
    (f : V → W) (r : ℕ) : Prop where
  fiber : ∀ y, Nat.card {x // f x = y} = r
  maps_edges : ∀ {x y}, G.Adj x y → H.Adj (f x) (f y)
  lift_unique : ∀ x y, H.Adj (f x) y → ∃! z, G.Adj x z ∧ f z = y

structure Matchings {D : Type} (B : SimpleGraph D) (O : Type) where
  move : D → D → Equiv.Perm O
  reverse : ∀ {a b}, B.Adj a b → move b a = (move a b).symm

def graph {D O : Type} {B : SimpleGraph D} (M : Matchings B O) : SimpleGraph (D × O) where
  Adj x y := B.Adj x.1 y.1 ∧ M.move x.1 y.1 x.2 = y.2
  symm := ⟨fun _ _ ⟨edge,eq⟩ => ⟨edge.symm, by rw [M.reverse edge,← eq,Equiv.symm_apply_apply]⟩⟩
  loopless := ⟨fun _ h => h.1.ne rfl⟩

def parent {D O S : Type} (v : D × (O × S)) : D × O := (v.1,v.2.1)

axiom quotient {D O S : Type} {B : SimpleGraph D} (M : Matchings B (O × S))
    (s₀ : S) (respects : ∀ a b (x y : O × S),
      (M.move a b x).1 = (M.move a b y).1 ↔ x.1 = y.1) :
    ∃ N : Matchings B O,
      (∀ a b x, N.move a b x.1 = (M.move a b x).1) ∧
      IsCover (graph M) (graph N) parent (Nat.card S)

end Lax956329.PermutationCovers
end
