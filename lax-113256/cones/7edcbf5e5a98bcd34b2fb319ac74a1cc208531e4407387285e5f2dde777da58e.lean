-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Max
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.List.OfFn
import Mathlib.Data.Real.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.Order.Lattice.Nat
import Mathlib.Tactic
import Mathlib.Tactic.Positivity

-- Lax183560.BranchDecompositions
section
namespace Lax183560.BranchDecompositions
end Lax183560.BranchDecompositions
end

-- Lax641446.FiniteCuts
section
namespace Lax641446.FiniteCuts

/-- An undirected rational-capacity graph.  Zero capacities encode absent edges.
There are no input demand weights: all distinct pairs have demand one. -/
structure Graph where
  n : ℕ
  two_le : 2 ≤ n
  capacity : Fin n → Fin n → ℚ
  nonnegative : ∀ i j, 0 ≤ capacity i j
  symmetric : ∀ i j, capacity i j = capacity j i
  diagonal : ∀ i, capacity i i = 0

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

/-- Signed numerator and positive denominator, both in binary. -/
def encodeRat (q : ℚ) : BitString :=
  decide (q.num < 0) :: (encodeNat q.num.natAbs ++ encodeNat q.den)

/-- A finite-stack, finite-alphabet Turing machine with a polynomial step bound.

Mathlib's `FinTM2` only supplies alphabet finiteness for the input stack.  The
extra condition here requires *every* stack alphabet to be finite.  Thus one
cannot store an arbitrary natural number or a function in a single stack symbol.
-/
def Polytime {α β : Type} (ea : α → BitString) (eb : β → BitString)
    (f : α → β) : Prop :=
  ∃ M : Turing.TM2ComputableInPolyTime ea eb f, ∀ k, Finite (M.tm.Γ k)

def encodeGraph (G : Graph) : BitString :=
  encodeNat G.n ++ (List.finRange G.n).flatMap (fun i =>
    (List.finRange G.n).flatMap (fun j => encodeRat (G.capacity i j)))

end Lax641446.GapReduction
end

-- Lax113256.Hierarchies
section
namespace Lax113256.Hierarchies

open Lax183560.BranchDecompositions Lax641446.GapReduction

variable {n : ℕ}

abbrev Weight (n : ℕ) := Fin n → Fin n → ℕ

structure Multigraph where
  n : ℕ
  multiplicity : Weight n
  symmetric : ∀ i j, multiplicity i j = multiplicity j i
  loopless : ∀ i, multiplicity i i = 0

def Multigraph.bits (M : Multigraph) : BitString := encodeNat M.n ++
  (List.finRange M.n).flatMap (fun i => (List.finRange M.n).flatMap (fun j => encodeNat (M.multiplicity i j)))

end Lax113256.Hierarchies
end

-- Lax641446.Clusters
section
namespace Lax641446.Clusters
end Lax641446.Clusters
end

-- Lax113256.PowerCuts
section
namespace Lax113256.PowerCuts

open Lax641446.FiniteCuts

def Tuple (n : ℕ) : ℕ → Type
  | 0 => Unit
  | d+1 => Fin n × Tuple n d

instance instDecidableEqTuple (n : ℕ) : (d : ℕ) → DecidableEq (Tuple n d)
  | 0 => inferInstanceAs (DecidableEq Unit)
  | d+1 => letI := instDecidableEqTuple n d; inferInstanceAs (DecidableEq (Fin n × Tuple n d))

end Lax113256.PowerCuts
end

-- Lax113256.RoundedPower
section
namespace Lax113256.RoundedPower

open Lax641446.FiniteCuts Lax641446.GapReduction Lax641446.Clusters Lax113256.Hierarchies Lax113256.PowerCuts

def rawEdge (J : Graph) : (d : ℕ) → Tuple J.n d → Tuple J.n d → ℚ
  | 0 => fun _ _ => 0
  | k+1 => fun (i,x) (j,y) =>
      (if x = y then J.capacity i j else 0) + (if i = j then rawEdge J k x y else 0)

theorem raw_symmetric (J : Graph) (k : ℕ) (x y : Tuple J.n k) :
    rawEdge J k x y = rawEdge J k y x := by
  induction k with
  | zero => rfl
  | succ k ih =>
    obtain ⟨i,x⟩ := x
    obtain ⟨j,y⟩ := y
    by_cases h : x = y <;> by_cases g : i = j <;>
      simp [rawEdge,J.symmetric i j,ih x y,h,g,eq_comm]

theorem raw_diagonal (J : Graph) (k : ℕ) (x : Tuple J.n k) : rawEdge J k x x = 0 := by
  induction k with
  | zero => rfl
  | succ k ih => obtain ⟨i,x⟩ := x; simp [rawEdge,J.diagonal,ih]

/-- The base-`n` index of a tuple, with the first coordinate most significant. -/
def tupleIndex (n : ℕ) : (d : ℕ) → Tuple n d ≃ Fin (n^d)
  | 0 => Equiv.ofUnique Unit (Fin 1)
  | d+1 => (Equiv.prodCongr (Equiv.refl _) (tupleIndex n d)).trans
      (finProdFinEquiv.trans (finCongr (by rw [pow_succ,Nat.mul_comm])))

def roundedGraph (J : Graph) (d : ℕ) : Multigraph where
  n := J.n ^ d
  multiplicity u v :=
    ⌈(J.n : ℚ)^(d+1) * rawEdge J d ((tupleIndex J.n d).symm u) ((tupleIndex J.n d).symm v)⌉₊
  symmetric u v := by rw [raw_symmetric]
  loopless u := by simp [raw_diagonal]

/-- The bit-complexity statement for the explicit rounded adjacency matrix. -/
axiom writer (d : ℕ) (hd : 0 < d) : Polytime encodeGraph Multigraph.bits (fun J => roundedGraph J d)

end Lax113256.RoundedPower
end
