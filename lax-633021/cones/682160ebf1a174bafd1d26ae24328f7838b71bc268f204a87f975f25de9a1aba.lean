-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Monoid.Unbundled.WithTop
import Mathlib.Analysis.Convex.Hull
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Real.Basic

-- Lax633021.ComponentTable
section
namespace Lax633021.ComponentTable

variable {n m : ℕ} {Q : Type} [AddCommMonoid Q]

abbrev SetOfVertices (n : ℕ) := Finset (Fin n)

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

def compatible (a : Fin m → Q) : Prop :=
  (∀ i, a i ∈ B.refs) ∧ B.accepts (∑ i, a i)

def maximizes (u : Fin m → Q → ℕ) (a : Fin m → Q) : Prop :=
  compatible B a ∧ ∀ b, compatible B b → ∑ i, u i (b i) ≤ ∑ i, u i (a i)

end Lax633021.ComponentTable
end

-- Lax633021.TableRows
section
namespace Lax633021.TableRows

open ComponentTable

open scoped Classical

variable {n m : ℕ} {Q : Type} [AddCommMonoid Q] [Fintype Q]
    {P : SetOfVertices n → Prop} (B : Table n m Q P) (u : Fin m → Q → ℕ)

noncomputable def start (q : Q) : WithBot ℕ := if q = 0 then 0 else ⊥

noncomputable def advance (i : Fin m) (f : Q → WithBot ℕ) (q : Q) : WithBot ℕ :=
  ((Finset.univ ×ˢ B.refs).filter fun p : Q × Q => p.1 + p.2 = q).sup
    fun p => f p.1 + ↑(u i p.2)

inductive Rows : Finset (Fin m) → (Q → WithBot ℕ) → Prop
  | base : Rows ∅ start
  | step {I f} (i : Fin m) (fresh : i ∉ I) (prev : Rows I f) :
      Rows (insert i I) (advance B u i f)

/-- The stored backpointers yield a compatible sequence meeting the final row. -/
def Winner (a : Fin m → Q) : Prop :=
  compatible B a ∧ ∃ f, Rows B u Finset.univ f ∧
    ∀ q, B.accepts q → f q ≤ ↑(∑ i, u i (a i))

axiom recover (f : Q → WithBot ℕ) (rows : Rows B u Finset.univ f)
    (heavy_ok : P B.heavy) :
    (∃ a, Winner B u a) ∧ ∀ a, Winner B u a → maximizes B u a

end Lax633021.TableRows
end
