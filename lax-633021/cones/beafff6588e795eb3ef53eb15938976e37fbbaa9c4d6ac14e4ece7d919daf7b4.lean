-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Convex.Hull
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Real.Basic

-- Lax633021.ComponentTable
section
namespace Lax633021.ComponentTable

variable {n m : ℕ} {Q : Type} [AddCommMonoid Q]

abbrev SetOfVertices (n : ℕ) := Finset (Fin n)

def mass (w : Fin n → ℕ) (S : SetOfVertices n) := ∑ v ∈ S, w v

def join (S : Fin m → SetOfVertices n) := Finset.univ.biUnion S

/-- The free sets in the children are disjoint from the new boundary. -/
structure Table (n m : ℕ) (Q : Type) [AddCommMonoid Q]
    (ok : SetOfVertices n → Prop) where
  heavy : SetOfVertices n
  part : Fin m → SetOfVertices n
  separate : ∀ i j, i ≠ j → Disjoint (part i) (part j)
  outside : ∀ i, Disjoint heavy (part i)
  state : Fin m → SetOfVertices n → Q
  tests : Set (Q → Prop)
  accepts : Q → Prop
  parent_test : accepts ∈ tests
  decode : ∀ S, (∀ i, S i ⊆ part i) →
    (ok (heavy ∪ join S) ↔ accepts (∑ i, state i (S i)))
  refs : Finset Q
  covers : ∀ J, ok J → heavy ⊆ J → ∀ i, state i (J ∩ part i) ∈ refs

variable {ok : SetOfVertices n → Prop} (B : Table n m Q ok)

def child (i : Fin m) (a : Q) (S : SetOfVertices n) : Prop :=
  S ⊆ B.part i ∧ ∀ f ∈ B.tests, ∀ c, f (a + c) → f (B.state i S + c)

def compatible (a : Fin m → Q) : Prop :=
  (∀ i, a i ∈ B.refs) ∧ B.accepts (∑ i, a i)

def maximizes (u : Fin m → Q → ℕ) (a : Fin m → Q) : Prop :=
  compatible B a ∧ ∀ b, compatible B b → ∑ i, u i (b i) ≤ ∑ i, u i (a i)

axiom combine (w : Fin n → ℕ) (loss : ℚ)
    (down : ∀ S J, S ⊆ J → ok J → ok S)
    (S : Fin m → Q → SetOfVertices n) (u : Fin m → Q → ℕ)
    (children : ∀ i, ∀ b ∈ B.refs, child B i b (S i b) ∧
      (∀ J, child B i b J → mass w J ≤ u i b) ∧ loss * u i b ≤ (mass w (S i b) : ℚ))
    (a : Fin m → Q) (best : maximizes B u a) :
    let U := ∑ i, u i (a i)
    let X := B.heavy ∪ join (fun i => S i (a i))
    ok X ∧ (mass w B.heavy : ℚ) + loss * U ≤ (mass w X : ℚ) ∧
      ∀ J, ok J → B.heavy ⊆ J → mass w (J ∩ join B.part) ≤ U

end Lax633021.ComponentTable
end
