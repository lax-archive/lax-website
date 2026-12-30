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
import Mathlib.Tactic
import Mathlib.Tactic.Positivity

-- Lax183560.BranchDecompositions
section
namespace Lax183560.BranchDecompositions

inductive BinaryTree (α : Type) where
  | leaf : α → BinaryTree α
  | fork : BinaryTree α → BinaryTree α → BinaryTree α

/-- Leaves with multiplicity, in left-to-right order. -/
def BinaryTree.leaves {α : Type} : BinaryTree α → List α
  | .leaf a => [a]
  | .fork left right => left.leaves ++ right.leaves

/-- A valid branch tree contains each element of the ground set once. -/
def BinaryTree.Valid {α : Type} [DecidableEq α]
    (t : BinaryTree α) (ground : Finset α) : Prop :=
  t.leaves.Nodup ∧ t.leaves.toFinset = ground

end Lax183560.BranchDecompositions
end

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

structure Literal where
  index : ℕ
  positive : Bool
  deriving DecidableEq

structure Clause where
  first : Literal
  second : Literal
  third : Literal
  deriving DecidableEq

/-- Exactly three literals per clause; repetitions are permitted. -/
abbrev Formula := List Clause

def Literal.encode (l : Literal) : BitString := l.positive :: encodeNat l.index

def Clause.encode (c : Clause) : BitString :=
  c.first.encode ++ c.second.encode ++ c.third.encode

def encodeFormula (F : Formula) : BitString :=
  encodeNat F.length ++ F.flatMap Clause.encode

end Lax641446.GapReduction
end

-- Lax113256.Hierarchies
section
namespace Lax113256.Hierarchies

open Lax183560.BranchDecompositions Lax641446.GapReduction

variable {n : ℕ}

abbrev Side (n : ℕ) := Finset (Fin n)

abbrev Weight (n : ℕ) := Fin n → Fin n → ℕ

def between (w : Weight n) (A B : Side n) : ℕ := ∑ u ∈ A, ∑ v ∈ B, w u v

def boundary (w : Weight n) (S : Side n) : ℕ := between w S (Finset.univ \ S)

def load (w : Weight n) : Lax183560.BranchDecompositions.BinaryTree (Fin n) → ℕ
  | .leaf _ => 0
  | .fork l r => between w l.leaves.toFinset r.leaves.toFinset + max (load w l) (load w r)

def HasLoad (w : Weight n) (k : ℕ) : Prop :=
  ∃ T : Lax183560.BranchDecompositions.BinaryTree (Fin n), T.Valid Finset.univ ∧ load w T ≤ k

structure Multigraph where
  n : ℕ
  multiplicity : Weight n
  symmetric : ∀ i j, multiplicity i j = multiplicity j i
  loopless : ∀ i, multiplicity i i = 0

def Multigraph.bits (M : Multigraph) : BitString := encodeNat M.n ++
  (List.finRange M.n).flatMap (fun i => (List.finRange M.n).flatMap (fun j => encodeNat (M.multiplicity i j)))

/-- The sum of the multiplicities over unordered vertex pairs. -/
def Multigraph.edgeCount (M : Multigraph) : ℚ :=
  (∑ x, ∑ y, (M.multiplicity x y : ℚ)) / 2

/-- A uniform bound on the number of incidences that must be wired explicitly. -/
def Multigraph.BoundedEdges {α : Type} (M : α → Multigraph) : Prop :=
  ∃ B : ℕ, ∀ x, (M x).edgeCount ≤ (B : ℚ) * ((M x).n : ℚ)^2

end Lax113256.Hierarchies
end

-- Lax920634.EdgeExpansion
section
namespace Lax920634.EdgeExpansion

/-- Boundary edges oriented from the set to its complement, each counted once. -/
def edgeBoundary {V : Type} (G : SimpleGraph V) (S : Set V) : Set (V × V) :=
  {e | e.1 ∈ S ∧ e.2 ∉ S ∧ G.Adj e.1 e.2}

end Lax920634.EdgeExpansion
end

-- Lax113256.WidthInstances
section
namespace Lax113256.WidthInstances

open Lax113256.Hierarchies Lax641446.GapReduction

structure CubicGraph where
  n : ℕ
  graph : SimpleGraph (Fin n)
  cubic : ∀ v, (graph.neighborSet v).ncard = 3
  bipartite : graph.IsBipartite

noncomputable def unitWeight (G : CubicGraph) : Weight G.n := by
  classical exact fun u v => if G.graph.Adj u v then 1 else 0

noncomputable def cut (G : CubicGraph) (S : Side G.n) : ℕ :=
  (Lax920634.EdgeExpansion.edgeBoundary G.graph (S : Set (Fin G.n))).ncard

structure Instance where
  G : CubicGraph
  k : ℕ
  positive : 0 < k

noncomputable def Instance.bits (I : Instance) : BitString := by
  classical
  exact encodeNat I.G.n ++ (List.finRange I.G.n).flatMap (fun u =>
    (List.finRange I.G.n).map (fun v => decide (I.G.graph.Adj u v))) ++ encodeNat I.k

end Lax113256.WidthInstances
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

end Lax113256.PortExpanders
end

-- Lax113256.CubicAssembly
section
namespace Lax113256.CubicAssembly

open Lax641446.GapReduction Lax113256.Hierarchies Lax113256.WidthInstances

axiom construct (c A : ℕ) (hc : 0 < c) (hA : 0 < A) (family : PortExpanders.Family c A)
    (h : ℕ) (hh : 0 < h) (M : Formula → Multigraph) (time : Polytime encodeFormula Multigraph.bits M)
    (bounded : Multigraph.BoundedEdges M) (size : ∀ F, h ≤ (M F).n) :
    ∃ R : Formula → Lax113256.WidthInstances.Instance, Polytime encodeFormula Instance.bits R ∧ ∀ F,
      let s := (M F).n ^ 2
      let C := 40002*(2+2*c)
      (R F).k = C*s+1 ∧
      (HasLoad (M F).multiplicity (40002*s) → HasLoad (unitWeight (R F).G) (C*s)) ∧
      ∃ ℓ : ℕ, s ≤ ℓ ∧ (R F).G.n = (M F).n*ℓ ∧
        ∀ S : Side (R F).G.n, ∃ (U : Side (M F).n) (j : ℕ),
          S.card ≤ U.card*ℓ+j ∧ U.card*ℓ ≤ S.card+j ∧
          j ≤ A * cut (R F).G S ∧ 2*boundary (M F).multiplicity U ≤ cut (R F).G S+j

end Lax113256.CubicAssembly
end
