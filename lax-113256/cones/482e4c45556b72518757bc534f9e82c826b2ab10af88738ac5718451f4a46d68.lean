-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Analysis.SpecialFunctions.Log.Base
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Bipartite
import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Finset.Max
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Fintype.EquivFin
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

-- Lax183560.BranchDecompositions
section
namespace Lax183560
end Lax183560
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
end Lax113256.Hierarchies
end

-- Lax183560.AncestorForest
section
namespace Lax183560
end Lax183560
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

-- Lax183560.CutRank
section
namespace Lax183560
end Lax183560
end

-- Lax271696.CliqueExpr
section
namespace Lax271696.CliqueExpr
end Lax271696.CliqueExpr
end

-- Lax113256.LayoutParameters
section
namespace Lax113256.LayoutParameters

open Lax113256.WidthInstances Lax113256.Hierarchies

open Lax183560 Lax271696.CliqueExpr

noncomputable section

inductive Parameter where
  | branchwidth | carvingWidth | minimumBisection | minimumLinearArrangement
  | rankWidth | linearRankWidth | mimWidth | linearMimWidth | simWidth | linearSimWidth
  | cliqueWidth | linearCliqueWidth | booleanWidth | linearBooleanWidth

end

end Lax113256.LayoutParameters
end

-- Lax113256.LayoutBounds
section
namespace Lax113256.LayoutBounds

open Lax113256.Hierarchies Lax113256.WidthInstances Lax113256.LayoutParameters

def scale (P : Parameter) (G : CubicGraph) : ℕ :=
  match P with
  | .minimumLinearArrangement => max 1 G.n
  | _ => 1

end Lax113256.LayoutBounds
end

-- Lax113256.LayoutThreshold
section
namespace Lax113256.LayoutThreshold

open Lax113256.WidthInstances Lax113256.LayoutParameters Lax113256.LayoutBounds Lax641446.GapReduction

def output (P : Parameter) (I : Lax113256.WidthInstances.Instance) : Lax113256.WidthInstances.Instance where
  G := I.G
  k := scale P I.G * (I.k+1)
  positive := Nat.mul_pos (by cases P <;> simp [scale]) (Nat.zero_lt_succ _)

axiom writer (P : Parameter) (R : Formula → Lax113256.WidthInstances.Instance)
    (time : Polytime encodeFormula Instance.bits R) :
    Polytime encodeFormula Instance.bits (fun F => output P (R F))

end Lax113256.LayoutThreshold
end
