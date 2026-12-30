-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Bipartite
import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Max
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.List.OfFn
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Rat.Defs
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card
import Mathlib.Data.ZMod.Basic
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.Order.Lattice.Nat
import Mathlib.Tactic.Positivity

-- Lax641446.FiniteCuts
section
namespace Lax641446.FiniteCuts
end Lax641446.FiniteCuts
end

-- Lax641446.GapReduction
section
namespace Lax641446.GapReduction

open Lax641446.FiniteCuts

abbrev BitString := List Bool

/-- A self-delimiting binary block: unary length, terminator, then the bits. -/
def block (s : BitString) : BitString := List.replicate s.length true ++ false :: s

/-- Binary, not unary, representation of a natural number, with a length prefix. -/
def encodeNat (n : ℕ) : BitString := block (Computability.encodeNat n)

/-- A finite-stack, finite-alphabet Turing machine with a polynomial step bound.

Mathlib's `FinTM2` only supplies alphabet finiteness for the input stack.  The
extra condition here requires *every* stack alphabet to be finite.  Thus one
cannot store an arbitrary natural number or a function in a single stack symbol.
-/
def Polytime {α β : Type} (ea : α → BitString) (eb : β → BitString)
    (f : α → β) : Prop :=
  ∃ M : Turing.TM2ComputableInPolyTime ea eb f, ∀ k, Finite (M.tm.Γ k)

end Lax641446.GapReduction
end

-- Lax920634.EdgeExpansion
section
namespace Lax920634.EdgeExpansion

/-- Boundary edges oriented from the set to its complement, each counted once. -/
def edgeBoundary {V : Type} (G : SimpleGraph V) (S : Set V) : Set (V × V) :=
  {e | e.1 ∈ S ∧ e.2 ∉ S ∧ G.Adj e.1 e.2}

end Lax920634.EdgeExpansion
end

-- Lax113256.PortExpanders
section
namespace Lax113256.PortExpanders

open Lax641446.GapReduction Lax920634.EdgeExpansion

structure Gadget where
  n : ℕ
  graph : SimpleGraph (Fin n)

noncomputable def Gadget.bits (F : Gadget) : BitString := by
  classical
  exact encodeNat F.n ++ (List.finRange F.n).flatMap (fun u =>
    (List.finRange F.n).map (fun v => decide (F.graph.Adj u v)))

def ports (F : Gadget) : Set (Fin F.n) := {v | (F.graph.neighborSet v).ncard = 2}

def Family (c A : ℕ) : Prop :=
  ∃ F : ℕ → Gadget, Polytime (fun b => List.replicate b true) Gadget.bits F ∧ ∀ b, 0 < b →
    let J := F b
    J.n ≤ c*b ∧ J.graph.IsBipartite ∧
    (∀ v, (J.graph.neighborSet v).ncard = 2 ∨ (J.graph.neighborSet v).ncard = 3) ∧
    (∀ v ∈ ports J, (J.graph.neighborSet v ∩ ports J).ncard = 1) ∧
    2*(b+2) ≤ (ports J).ncard ∧
    ∀ U : Set (Fin J.n), min U.ncard Uᶜ.ncard ≤ A * (edgeBoundary J.graph U).ncard

axiom family : ∃ c A : ℕ, 0 < c ∧ 0 < A ∧ Family c A

end Lax113256.PortExpanders
end
