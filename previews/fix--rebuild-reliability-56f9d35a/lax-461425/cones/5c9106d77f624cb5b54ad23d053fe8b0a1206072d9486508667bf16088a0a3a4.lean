-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Combinatorics.SimpleGraph.Subgraph
import Mathlib.Data.Set.Card
import Mathlib.Order.SetNotation

-- Lax871432.GraphClasses
section
namespace Lax871432.GraphClasses

/-- A class of finite simple graphs, given by an isomorphism-invariant predicate on the
finite simple graphs. -/
structure GraphClass where
  /-- The graphs of the class. -/
  Mem : ∀ {V : Type} [Finite V], SimpleGraph V → Prop
  /-- The class is invariant under isomorphism. -/
  mem_congr : ∀ {V W : Type} [Finite V] [Finite W] {F : SimpleGraph V} {F' : SimpleGraph W},
    Nonempty (F ≃g F') → (Mem F ↔ Mem F')

end Lax871432.GraphClasses
end

-- Lax461425.Oddomorphisms
section
namespace Lax461425.Oddomorphisms

open Lax871432.GraphClasses

variable {V W : Type*} {F : SimpleGraph V} {G : SimpleGraph W}

/-- The neighbours of `a` in `F` that `φ` maps to `x`, i.e. `N_F(a) ∩ φ⁻¹(x)`. -/
def neighborsOver (φ : F →g G) (a : V) (x : W) : Set V :=
  {b | F.Adj a b ∧ φ b = x}

/-- `a` is `φ`-even: it has an even number of neighbours over every neighbour of `φ a`. -/
def IsEven (φ : F →g G) (a : V) : Prop :=
  ∀ x, G.Adj (φ a) x → Even (neighborsOver φ a x).ncard

/-- `a` is `φ`-odd: it has an odd number of neighbours over every neighbour of `φ a`. -/
def IsOdd (φ : F →g G) (a : V) : Prop :=
  ∀ x, G.Adj (φ a) x → Odd (neighborsOver φ a x).ncard

/-- `φ` is an oddomorphism: every vertex is `φ`-even or `φ`-odd, and every fibre contains an
odd number of `φ`-odd vertices. -/
structure IsOddomorphism (φ : F →g G) : Prop where
  even_or_odd : ∀ a, IsEven φ a ∨ IsOdd φ a
  odd_card_fibre : ∀ x, Odd {a | φ a = x ∧ IsOdd φ a}.ncard

/-- `φ` is a weak oddomorphism: its restriction to some subgraph of `F` is an oddomorphism. -/
def IsWeakOddomorphism (φ : F →g G) : Prop :=
  ∃ F' : F.Subgraph, IsOddomorphism (φ.comp F'.hom)

/-- `𝓕` is closed under weak oddomorphisms: the target of a weak oddomorphism from a member
is a member. -/
def IsWeakOddomorphismClosed (𝓕 : GraphClass) : Prop :=
  ∀ {V W : Type} [Finite V] [Finite W] {F : SimpleGraph V} {G : SimpleGraph W} (φ : F →g G),
    IsWeakOddomorphism φ → 𝓕.Mem F → 𝓕.Mem G

end Lax461425.Oddomorphisms
end
