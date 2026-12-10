-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.MvPolynomial.Basic
import Mathlib.Algebra.MvPolynomial.Rename
import Mathlib.Analysis.SpecialFunctions.Log.Base
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Set.Card
import Mathlib.Data.Set.Finite.List
import Mathlib.GroupTheory.Perm.Basic
import Mathlib.Logic.Relation

-- Lax461425.Circuits
section
namespace Lax461425.Circuits.Circuit.ComputesAt
end Lax461425.Circuits.Circuit.ComputesAt

namespace Lax461425.Circuits

/-- The label of a gate: a variable, a constant, or one of the operations `+` and `×`. -/
inductive GateLabel (V K : Type*) where
  | var (x : V)
  | const (c : K)
  | add
  | mul

namespace GateLabel

variable {V K : Type*}

/-- Input gates are the gates labelled by a variable or a constant. -/
def IsInput : GateLabel V K → Prop
  | var _ => True
  | const _ => True
  | add => False
  | mul => False

end GateLabel

/-- An algebraic circuit with variables `V` and constants from `K`. -/
structure Circuit (V K : Type*) where
  /-- The finite set of gates. -/
  Gate : Type
  [fintypeGate : Fintype Gate]
  /-- The label of each gate. -/
  label : Gate → GateLabel V K
  /-- `wire g h` is the multiplicity of the wire from `h` into `g`. -/
  wire : Gate → Gate → ℕ
  /-- The output gate. -/
  out : Gate
  /-- Input gates have no children. -/
  wire_eq_zero_of_isInput : ∀ g h, (label g).IsInput → wire g h = 0
  /-- There is no directed cycle. -/
  acyclic : ∀ g, ¬ Relation.TransGen (fun h g => 0 < wire g h) g g
  /-- Every gate lies on a path to the output gate. -/
  reaches_out : ∀ g, Relation.ReflTransGen (fun h g => 0 < wire g h) g out

attribute [instance] Circuit.fintypeGate

namespace Circuit

variable {V K : Type*} (C : Circuit V K)

end Circuit

end Lax461425.Circuits
end

-- Lax461425.MatrixSymmetry
section
namespace Lax461425.MatrixSymmetry
end Lax461425.MatrixSymmetry
end

-- Lax461425.SymmetricFamilies
section
namespace Lax461425.SymmetricFamilies

open MatrixSymmetry

/-- Polynomials in the variables of an `n × n` matrix. -/
abbrev MatrixPolynomial (n : ℕ) (K : Type*) [CommSemiring K] :=
  MvPolynomial (Fin n × Fin n) K

end Lax461425.SymmetricFamilies
end

-- Lax461425.HomomorphismPolynomials
section
open Lax461425.SymmetricFamilies (MatrixPolynomial)

namespace Lax461425.HomomorphismPolynomials

/-- A finite bipartite multigraph with bipartition `A ⊎ B`. -/
structure Pattern where
  /-- The left side of the bipartition. -/
  A : Type
  /-- The right side of the bipartition. -/
  B : Type
  [fintypeA : Fintype A]
  [decEqA : DecidableEq A]
  [fintypeB : Fintype B]
  [decEqB : DecidableEq B]
  /-- `mult a b` is the number of edges between `a` and `b`. -/
  mult : A → B → ℕ

attribute [instance] Pattern.fintypeA Pattern.decEqA Pattern.fintypeB Pattern.decEqB

end Lax461425.HomomorphismPolynomials
end

-- Lax461425.Supports
section
namespace Lax461425.Supports
end Lax461425.Supports
end

-- Lax461425.DepthHierarchy
section
namespace Lax461425.DepthHierarchy

open Circuits MatrixSymmetry Supports HomomorphismPolynomials

/-- The words over `Fin n` of length at most `Δ` whose length satisfies `p`. -/
abbrev Words (Δ n : ℕ) (p : ℕ → Prop) : Type :=
  {w : List (Fin n) // w.length ≤ Δ ∧ p w.length}

instance (Δ n : ℕ) (p : ℕ → Prop) : Finite (Words Δ n p) :=
  ((List.finite_length_le (Fin n) Δ).subset fun _ hw => hw.1).to_subtype

/-- The full `n`-ary tree `T_{Δ,n}` of depth `Δ`: its vertices are the words over `Fin n` of
length at most `Δ`, words of even length on the left and of odd length on the right, and a word
`w` is adjacent to the words `w ++ [i]`. -/
noncomputable def fullTree (Δ n : ℕ) : Pattern where
  A := Words Δ n Even
  B := Words Δ n Odd
  fintypeA := Fintype.ofFinite _
  fintypeB := Fintype.ofFinite _
  decEqA := inferInstance
  decEqB := inferInstance
  mult a b := by
    classical
    exact if (∃ i, b.1 = a.1 ++ [i]) ∨ ∃ i, a.1 = b.1 ++ [i] then 1 else 0

end Lax461425.DepthHierarchy
end
