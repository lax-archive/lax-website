-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.MvPolynomial.Basic
import Mathlib.Algebra.MvPolynomial.Rename
import Mathlib.Data.Set.Card
import Mathlib.GroupTheory.Perm.Basic
import Mathlib.LinearAlgebra.Matrix.Permanent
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

-- Lax461425.Permanent
section
open Lax461425.SymmetricFamilies (MatrixPolynomial)

namespace Lax461425.Permanent

open MatrixSymmetry

/-- An affine linear polynomial, given by a constant and finitely many variable coefficients. -/
def IsAffine {V K : Type*} [CommSemiring K] (p : MvPolynomial V K) : Prop :=
  ∃ (c : K) (s : Finset V) (a : V → K),
    p = MvPolynomial.C c + ∑ v ∈ s, MvPolynomial.C (a v) * MvPolynomial.X v

/-- A symmetric affine projection of a permanent, with no restriction on the source order.
The finite index type is nonempty, corresponding to source order at least one. -/
def IsSymmetricProjection {V G K : Type*} [Group G] [CommSemiring K]
    (ρ : G →* Equiv.Perm V) (p : MvPolynomial V K) : Prop :=
  ∃ (A : Type) (_ : Fintype A) (_ : DecidableEq A) (_ : Nonempty A)
      (M : Matrix A A (MvPolynomial V K)),
    p = Matrix.permanent M ∧ (∀ i j, IsAffine (M i j)) ∧
      ∀ γ, ∃ α β : Equiv.Perm A,
        ∀ i j, M (α i) (β j) = MvPolynomial.rename (ρ γ) (M i j)

end Lax461425.Permanent
end
