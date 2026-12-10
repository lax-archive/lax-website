-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.MvPolynomial.Basic
import Mathlib.Algebra.MvPolynomial.Rename
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Set.Card
import Mathlib.GroupTheory.Perm.Basic
import Mathlib.LinearAlgebra.Span.Defs
import Mathlib.Logic.Relation

-- Lax461425.Circuits
section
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

/-- Rename the variable of a label along `π`, keeping constants and operations fixed. -/
def map (π : V → V) : GateLabel V K → GateLabel V K
  | var x => var (π x)
  | const c => const c
  | add => add
  | mul => mul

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

/-- `C.ComputesAt g p`: the gate `g` computes the polynomial `p`. A sum or product gate
computes the sum or product of polynomials `q h` computed at its children `h`, counted with
multiplicity. -/
inductive ComputesAt [CommSemiring K] (C : Circuit V K) : C.Gate → MvPolynomial V K → Prop
  | var {g : C.Gate} {x : V} : C.label g = .var x → C.ComputesAt g (MvPolynomial.X x)
  | const {g : C.Gate} {c : K} : C.label g = .const c → C.ComputesAt g (MvPolynomial.C c)
  | add {g : C.Gate} (q : C.Gate → MvPolynomial V K) : C.label g = .add →
      (∀ h, 0 < C.wire g h → C.ComputesAt h (q h)) → C.ComputesAt g (∑ h, C.wire g h • q h)
  | mul {g : C.Gate} (q : C.Gate → MvPolynomial V K) : C.label g = .mul →
      (∀ h, 0 < C.wire g h → C.ComputesAt h (q h)) → C.ComputesAt g (∏ h, q h ^ C.wire g h)

/-- The circuit computes the polynomial `p` at its output gate. -/
def Computes [CommSemiring K] (p : MvPolynomial V K) : Prop :=
  C.ComputesAt C.out p

end Circuit

end Lax461425.Circuits
end

-- Lax461425.CircuitProperties
section
namespace Lax461425.CircuitProperties

open Circuits

open scoped Classical

/-- A formula has no parallel wires and may share inputs, while each noninput gate has
at most one outgoing wire. -/
def IsFormula {V K : Type*} (C : Circuit V K) : Prop :=
  (∀ g h, C.wire g h ≤ 1) ∧
    ∀ g, ¬ (C.label g).IsInput → ∑ h, C.wire h g ≤ 1

end Lax461425.CircuitProperties
end

-- Lax461425.MatrixSymmetry
section
namespace Lax461425.MatrixSymmetry

open Circuits

/-- The group `Γₙ = Symₙ × Symₙ` permuting rows and columns. -/
abbrev Γ (n : ℕ) := Equiv.Perm (Fin n) × Equiv.Perm (Fin n)

variable {V K : Type*}

/-- The permutation `σ` of the gates is a circuit automorphism extending the renaming `π` of
the variables. -/
def Extends (C : Circuit V K) (σ : C.Gate ≃ C.Gate) (π : V → V) : Prop :=
  (∀ g, C.label (σ g) = (C.label g).map π) ∧ ∀ g h, C.wire (σ g) (σ h) = C.wire g h

variable {n : ℕ} (C : Circuit (Fin n × Fin n) K)

end Lax461425.MatrixSymmetry
end

-- Lax461425.SymmetricFamilies
section
namespace Lax461425.SymmetricFamilies

open MatrixSymmetry

/-- Polynomials in the variables of an `n × n` matrix. -/
abbrev MatrixPolynomial (n : ℕ) (K : Type*) [CommSemiring K] :=
  MvPolynomial (Fin n × Fin n) K

/-- A one-parameter family of polynomials in square matrix variables. -/
abbrev MatrixFamily (K : Type*) [CommSemiring K] :=
  ∀ n : ℕ, MatrixPolynomial n K

end Lax461425.SymmetricFamilies
end

-- Lax461425.SymmetricClasses
section
open Lax461425.CircuitProperties

namespace Lax461425.SymmetricClasses

open Circuits MatrixSymmetry SymmetricFamilies

/-- A polynomial bound, including finitely many exceptional indices. -/
def PolynomiallyBounded (q : ℕ → ℕ) : Prop :=
  ∃ c d : ℕ, ∀ n, q n ≤ c * (n + 1) ^ d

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

/-- Sum over Boolean auxiliary assignments; distinct Booleans are counted separately even
in positive characteristic. -/
noncomputable def boolSum {X Y K : Type*} [Fintype Y] [CommSemiring K]
    (g : MvPolynomial (X ⊕ Y) K) : MvPolynomial X K :=
  ∑ e : Y → Bool, MvPolynomial.eval₂ MvPolynomial.C
    (Sum.elim MvPolynomial.X (fun y => MvPolynomial.C (if e y then 1 else 0))) g

/-- Every element of the acting group extends to a circuit automorphism. -/
def Symmetric {G V K : Type*} [Group G] (ρ : G →* Equiv.Perm V)
    (C : Circuit V K) : Prop :=
  ∀ γ : G, ∃ σ : C.Gate ≃ C.Gate, Extends C σ (ρ γ)

/-- Orbit under all automorphisms extending some element of the acting group. -/
def orbit {G V K : Type*} [Group G] (ρ : G →* Equiv.Perm V)
    (C : Circuit V K) (g : C.Gate) : Set C.Gate :=
  {g' | ∃ (γ : G) (σ : C.Gate ≃ C.Gate), Extends C σ (ρ γ) ∧ σ g = g'}

/-- The largest gate orbit for a specified variable action. -/
noncomputable def orbitSize {G V K : Type*} [Group G] (ρ : G →* Equiv.Perm V)
    (C : Circuit V K) : ℕ :=
  Finset.univ.sup fun g => (orbit ρ C g).ncard

/-- Hypercube-sum witnesses with polynomially many auxiliary variables and polynomial gate
orbits for the joint action. -/
def InHyperCubeSumClass {K : Type*} [CommSemiring K]
    (P : ∀ {V : Type}, Circuit V K → Prop) (f : MatrixFamily K) : Prop :=
  ∃ q b : ℕ → ℕ, PolynomiallyBounded q ∧ PolynomiallyBounded b ∧ ∀ n,
    ∃ (ρ : Γ n →* Equiv.Perm (Fin (q n)))
      (g : MvPolynomial ((Fin n × Fin n) ⊕ Fin (q n)) K)
      (C : Circuit ((Fin n × Fin n) ⊕ Fin (q n)) K),
      C.Computes g ∧ Symmetric (jointAction ρ) C ∧
      orbitSize (jointAction ρ) C ≤ b n ∧ P C ∧ boolSum g = f n

/-- The symmetric analogue of VNP. -/
def InSymVNP {K : Type*} [CommSemiring K] (f : MatrixFamily K) : Prop :=
  InHyperCubeSumClass (fun _ => True) f

/-- The formula-witness variant of symmetric VNP. -/
def InSymVNPFormula {K : Type*} [CommSemiring K] (f : MatrixFamily K) : Prop :=
  InHyperCubeSumClass (fun C => IsFormula C) f

end Lax461425.SymmetricVNP
end

-- Lax461425.BooleanSumSymmetry
section
namespace Lax461425.BooleanSumSymmetry
end Lax461425.BooleanSumSymmetry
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

-- Lax461425.HomomorphismSpanning
section
namespace Lax461425.HomomorphismSpanning
end Lax461425.HomomorphismSpanning
end

-- Lax461425.SymmetricFormulaWitness
section
namespace Lax461425.SymmetricFormulaWitness
end Lax461425.SymmetricFormulaWitness
end

-- Lax461425.FormulaWitnessEquivalence
section
namespace Lax461425.FormulaWitnessEquivalence

open SymmetricFamilies SymmetricClasses SymmetricVNP

/-- Formula witnesses and circuit witnesses define the same Boolean-sum class. -/
axiom formula_witnesses_iff {K : Type*} [Field K] [CharZero K] (f : MatrixFamily K) :
    InSymVNP f ↔ InSymVNPFormula f

end Lax461425.FormulaWitnessEquivalence
end
