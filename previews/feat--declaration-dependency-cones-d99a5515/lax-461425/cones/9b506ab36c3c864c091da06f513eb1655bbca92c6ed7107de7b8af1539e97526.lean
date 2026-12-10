-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.MvPolynomial.Basic
import Mathlib.Algebra.MvPolynomial.Rename
import Mathlib.Data.Set.Card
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

-- Lax461425.CircuitProperties
section
namespace Lax461425.CircuitProperties
end Lax461425.CircuitProperties
end

-- Lax461425.MatrixSymmetry
section
namespace Lax461425.MatrixSymmetry

open Circuits

/-- The group `Γₙ = Symₙ × Symₙ` permuting rows and columns. -/
abbrev Γ (n : ℕ) := Equiv.Perm (Fin n) × Equiv.Perm (Fin n)

variable {V K : Type*}

variable {n : ℕ} (C : Circuit (Fin n × Fin n) K)

end Lax461425.MatrixSymmetry
end

-- Lax461425.SymmetricFamilies
section
namespace Lax461425.SymmetricFamilies
end Lax461425.SymmetricFamilies
end

-- Lax461425.SymmetricClasses
section
namespace Lax461425.SymmetricClasses
end Lax461425.SymmetricClasses
end

-- Lax461425.SymmetricVNP
section
open Lax461425.CircuitProperties

namespace Lax461425.SymmetricVNP

open Circuits MatrixSymmetry SymmetricFamilies SymmetricClasses

open scoped Classical

/-- The permutation action on matrix variables. -/
def matrixAction (n : ℕ) : Γ n →* Equiv.Perm (Fin n × Fin n) where
  toFun γ := Equiv.prodCongr γ.1 γ.2
  map_one' := rfl
  map_mul' _ _ := rfl

/-- The joint action on matrix and auxiliary variables. -/
def jointAction {n : ℕ} {Y : Type*} (ρ : Γ n →* Equiv.Perm Y) :
    Γ n →* Equiv.Perm ((Fin n × Fin n) ⊕ Y) where
  toFun γ := Equiv.sumCongr (matrixAction n γ) (ρ γ)
  map_one' := by ext x; cases x <;> simp [matrixAction]
  map_mul' γ δ := by ext x; cases x <;> simp [matrixAction]

end Lax461425.SymmetricVNP
end
