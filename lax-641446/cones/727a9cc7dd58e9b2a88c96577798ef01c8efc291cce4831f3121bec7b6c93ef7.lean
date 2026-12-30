-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.CharP.Two
import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Algebra.Polynomial.Splits
import Mathlib.Algebra.Polynomial.Taylor
import Mathlib.Data.List.OfFn
import Mathlib.Data.Nat.Log
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.FieldTheory.IsAlgClosed.Basic
import Mathlib.FieldTheory.RatFunc.AsPolynomial
import Mathlib.FieldTheory.Separable
import Mathlib.GroupTheory.Index
import Mathlib.LinearAlgebra.Basis.Defs
import Mathlib.LinearAlgebra.Charpoly.BaseChange
import Mathlib.LinearAlgebra.Determinant
import Mathlib.LinearAlgebra.Dimension.Constructions
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.LinearAlgebra.FreeModule.Finite.Quotient
import Mathlib.LinearAlgebra.Matrix.Block
import Mathlib.LinearAlgebra.Matrix.Nondegenerate
import Mathlib.LinearAlgebra.Matrix.ToLinearEquiv
import Mathlib.LinearAlgebra.TensorProduct.Basis
import Mathlib.RingTheory.AdjoinRoot
import Mathlib.RingTheory.AlgebraTower
import Mathlib.RingTheory.Algebraic.Basic
import Mathlib.RingTheory.Discriminant
import Mathlib.RingTheory.IntegralClosure.Algebra.Basic
import Mathlib.RingTheory.IntegralClosure.IntegrallyClosed
import Mathlib.RingTheory.LaurentSeries
import Mathlib.RingTheory.Norm.Basic
import Mathlib.RingTheory.Norm.Transitivity
import Mathlib.RingTheory.Polynomial.DegreeLT
import Mathlib.RingTheory.Polynomial.Eisenstein.Basic
import Mathlib.RingTheory.PowerSeries.Expand
import Mathlib.RingTheory.PowerSeries.Inverse
import Mathlib.RingTheory.PowerSeries.Substitution
import Mathlib.RingTheory.TensorProduct.Basic
import Mathlib.RingTheory.TensorProduct.Maps
import Mathlib.Tactic

-- Lax641446.RowElimination
section
namespace Lax641446.RowElimination

abbrev Row (F : Type) (m : ℕ) := Fin m → F

variable {F : Type} [Field F] {m n : ℕ}

noncomputable def space (B : List (Row F m)) :=
  Submodule.span F {v | v ∈ B}

def tabulate (x : Row F m) : Row F m :=
  let v := List.ofFn x
  fun i => v.get (i.cast List.length_ofFn.symm)

def dot (a x : Row F m) := ∑ i, x i * a i

def units (F : Type) [Field F] (m : ℕ) : List (Row F m) :=
  List.ofFn fun i => Pi.single i 1

variable [DecidableEq F]

def pivot (B : List (Row F m)) (f : Row F m → F) : Row F m :=
  match B.find? (fun v => decide (f v≠0)) with
  | none => 0
  | some p => (f p)⁻¹ • p

def eliminate (B : List (Row F m)) (f : Row F m → F) :=
  let p := pivot B f
  B.map fun v => tabulate (v - f v • p)

def solve (A : List (Row F m)) :=
  A.foldl (fun B a => eliminate B (dot a)) (units F m)

end Lax641446.RowElimination
end

-- Lax641446.TowerAlgorithmBounds
section
namespace Lax641446.TowerAlgorithmBounds

def monomialShift (r n N : ℕ) := (n+2)*r*N^2

def window (r n N : ℕ) := (2*N-1)*monomialShift r n N+(r+1)

end Lax641446.TowerAlgorithmBounds
end

-- Lax641446.FiniteWeights
section
namespace Lax641446.FiniteWeights
end Lax641446.FiniteWeights
end

-- Lax641446.EvaluationPencil
section
namespace Lax641446.EvaluationPencil

open Lax641446.FiniteWeights

open scoped BigOperators Classical

noncomputable section

variable {K : Type} [Field K] {m : ℕ}

def squareSpace (L : Submodule K (Fin m → K)) := Submodule.span K {w | ∃ f∈L, ∃ g∈L, w=f*g}

/-- The norm polynomial counts vanishing branches above each base value with multiplicity. -/
def NormControl (L : Submodule K (Fin m → K)) (rate : ℝ) : Prop :=
  ∃ base : Fin m → K, ∀ g ∈ squareSpace L, g ≠ 0 → ∃ p : Polynomial K, p ≠ 0 ∧
    (p.natDegree:ℝ) ≤ rate*m ∧ ∀ a : K,
    ((Finset.univ.filter (fun j => g j = 0)).val.map base).count a ≤ p.rootMultiplicity a

end

end Lax641446.EvaluationPencil
end

-- Lax641446.TowerIntegral
section
namespace Lax641446.TowerIntegral

noncomputable section

variable {K : Type} [Field K]

abbrev incl (K : Type) [Field K] := algebraMap (PowerSeries K) (LaurentSeries K)

def parameterMap (z : PowerSeries K) (hz : z.constantCoeff=0) : PowerSeries K →+* PowerSeries K :=
  (PowerSeries.substAlgHom (R:=K) (PowerSeries.HasSubst.of_constantCoeff_zero hz)).toRingHom

end

end Lax641446.TowerIntegral
end

-- Lax641446.TowerInfinity
section
namespace Lax641446.TowerInfinity

open Polynomial Lax641446.TowerIntegral

noncomputable section

variable {K F : Type} [Field K] [Field F]

def rhs (r : ℕ) (x : F) := ((x⁻¹)^r + x⁻¹)⁻¹

end

end Lax641446.TowerInfinity
end

-- Lax641446.TowerField
section
namespace Lax641446.TowerField

open Lax641446.TowerInfinity Lax641446.TowerIntegral

open scoped BigOperators Classical

noncomputable section

structure Level (K : Type) [Field K] (r n : ℕ) where
  F : Type
  [field : Field F]
  [base : Algebra (RatFunc K) F]
  x : Fin (n+1) → F
  initial : x (Fin.last n) = algebraMap (RatFunc K) F RatFunc.X⁻¹
  equations : ∀ i : Fin n, (x i.castSucc)^r + x i.castSucc = rhs r (x i.succ)
  basis : Module.Basis (Fin n → Fin r) (RatFunc K) F
  monomials : ∀ u, basis u = ∏ i : Fin n, (x i.castSucc)^(u i:ℕ)
  trace_one : ∀ [CharP K 2] (s : ℕ), 0<s → r=2^s → Algebra.discr (RatFunc K) basis=1
  embed : F →+* LaurentSeries K
  pole : embed (x 0) = (incl K PowerSeries.X)⁻¹

attribute [instance] Level.field Level.base

end

end Lax641446.TowerField
end

-- Lax641446.TowerRamifiedModel
section
namespace Lax641446.TowerRamifiedModel

open Lax641446.TowerIntegral

open scoped Classical

noncomputable section

structure Extension (K E : Type) [Field K] [Field E] (c : E ≃+* LaurentSeries K) (r : ℕ) (b : E) where
  T : Type
  [field : Field T]
  [base : Algebra E T]
  chart : T ≃+* LaurentSeries K
  generator : T
  equation : generator^r+generator=algebraMap E T b
  pole : chart generator=(incl K PowerSeries.X)⁻¹
  basis : Module.Basis (Fin r) E T
  powers : ∀ i, basis i=generator⁻¹^(i:ℕ)
  regular : ∀ t : T, chart t∈Set.range (incl K) ↔ ∀ i, c (basis.repr t i)∈Set.range (incl K)
  norm : ∀ t : T, t≠0 → (c (Algebra.norm E t)).order=(chart t).order
  disc : (c (Algebra.discr E basis)).order=(2*((r:ℤ)-1))
  substitution : ∃ (z : PowerSeries K) (hz : z.constantCoeff=0), z.order=r ∧
    ∀ f : PowerSeries K, chart (algebraMap E T (c.symm (incl K f)))=incl K (parameterMap z hz f)

attribute [instance] Extension.field Extension.base

end

end Lax641446.TowerRamifiedModel
end

-- Lax641446.TowerRamifiedRun
section
namespace Lax641446.TowerRamifiedRun

open Lax641446.TowerIntegral Lax641446.TowerInfinity

open scoped Classical BigOperators

noncomputable section

structure Run (K : Type) [Field K] (r n : ℕ) (x : LaurentSeries K) where
  E : Type
  [field : Field E]
  [base : Algebra (LaurentSeries K) E]
  chart : E ≃+* LaurentSeries K
  y : Fin (n+1) → E
  initial : y (Fin.last n)=algebraMap (LaurentSeries K) E x
  steps : ∀ i : Fin n, (y i.castSucc)^r+y i.castSucc=rhs r (y i.succ)
  next_pole : (chart (rhs r (y 0))).order= -1
  basis : Module.Basis (Fin n → Fin r) (LaurentSeries K) E
  monomials : ∀ u, basis u=∏ i : Fin n,(y i.castSucc)⁻¹^(u i:ℕ)
  regular : ∀ t : E, chart t∈Set.range (incl K) ↔ ∀ u, basis.repr t u∈Set.range (incl K)
  norm : ∀ t : E, t≠0 → (Algebra.norm (LaurentSeries K) t).order=(chart t).order
  discr_ne : Algebra.discr (LaurentSeries K) basis≠0
  disc : (Algebra.discr (LaurentSeries K) basis).order=2*((r:ℤ)^n-1)

attribute [instance] Run.field Run.base

end

end Lax641446.TowerRamifiedRun
end

-- Lax641446.TowerZeroBranches
section
namespace Lax641446.TowerZeroBranches
end Lax641446.TowerZeroBranches
end

-- Lax641446.TowerBranchData
section
namespace Lax641446.TowerBranchData

open Lax641446.TowerIntegral Lax641446.TowerInfinity Lax641446.TowerZeroBranches

open scoped Classical BigOperators

noncomputable section

structure Data (K : Type) [Field K] (r n : ℕ) (x : LaurentSeries K) where
  I : Type
  [finiteI : Fintype I]
  [orderI : LinearOrder I]
  J : I → Type
  [finiteJ : ∀ i, Fintype (J i)]
  [decJ : ∀ i, DecidableEq (J i)]
  E : I → Type
  [field : ∀ i, Field (E i)]
  [base : ∀ i, Algebra (LaurentSeries K) (E i)]
  chart : ∀ i, E i ≃+* LaurentSeries K
  y : ∀ i, Fin (n+1) → E i
  initial : ∀ i, y i (Fin.last n)=algebraMap (LaurentSeries K) (E i) x
  steps : ∀ i (a : Fin n), (y i a.castSucc)^r+y i a.castSucc=rhs r (y i a.succ)
  basis : ∀ i, Module.Basis (J i) (LaurentSeries K) (E i)
  monomials : ∀ i j, ∃ v : Fin n → ℕ, basis i j=∏ a : Fin n, (y i a.castSucc)⁻¹^(v a)
  separate : ∀ i j, i≠j → ∃ (l : Fin (n+1)) (a b : LaurentSeries K), a≠b ∧
    y i l=algebraMap (LaurentSeries K) (E i) a ∧ y j l=algebraMap (LaurentSeries K) (E j) b
  regular : ∀ i (t : E i), chart i t∈Set.range (incl K) ↔ ∀ j, (basis i).repr t j∈Set.range (incl K)
  norm : ∀ i (t : E i), t≠0 → (Algebra.norm (LaurentSeries K) t).order=(chart i t).order
  discr_ne : ∀ i, Algebra.discr (LaurentSeries K) (basis i)≠0
  disc : ∀ i, (Algebra.discr (LaurentSeries K) (basis i)).order=2*((Fintype.card (J i):ℤ)-1)
  degree : ∑ i, Fintype.card (J i)=r^n

attribute [instance] Data.finiteI Data.orderI Data.finiteJ Data.decJ Data.field Data.base

end

end Lax641446.TowerBranchData
end

-- Lax641446.TowerLocalBasis
section
namespace Lax641446.TowerLocalBasis
end Lax641446.TowerLocalBasis
end

-- Lax641446.TowerJets
section
namespace Lax641446.TowerJets
end Lax641446.TowerJets
end

-- Lax641446.TowerGlobalSpace
section
namespace Lax641446.TowerGlobalSpace
end Lax641446.TowerGlobalSpace
end

-- Lax641446.TowerGroundSpace
section
namespace Lax641446.TowerGroundSpace
end Lax641446.TowerGroundSpace
end

-- Lax641446.TowerZeroCount
section
namespace Lax641446.TowerZeroCount
end Lax641446.TowerZeroCount
end

-- Lax641446.TowerCompanion
section
namespace Lax641446.TowerCompanion

open Lax641446.TowerField Lax641446.TowerInfinity

inductive Term where
  | zero | one | first | reciprocal
  | add (a b : Term) | neg (a : Term) | mul (a b : Term)
  deriving Repr

namespace Term

end Term

abbrev Index (r n : ℕ) := Fin n → Fin r

abbrev Entries (r n : ℕ) := Index r n → Index r n → Term

def same {r n : ℕ} (i j : Index r n) : Bool := finFunctionFinEquiv i == finFunctionFinEquiv j

def scalar {r n : ℕ} (c : Term) : Entries r n := fun i j => if same i j then c else .zero

def plus {r n : ℕ} (A B : Entries r n) : Entries r n := fun i j => .add (A i j) (B i j)

def product {r n : ℕ} (A B : Entries r n) : Entries r n := fun i j =>
  (List.ofFn fun k : Fin (r^n) =>
    let l := finFunctionFinEquiv.symm k
    Term.mul (A i l) (B l j)).foldr Term.add Term.zero

def power {r n : ℕ} (A : Entries r n) : ℕ → Entries r n
  | 0 => scalar .one
  | e+1 => product (power A e) A

def lift {r n : ℕ} (A : Entries r n) : Entries r (n+1) := fun i j =>
  if i 0=j 0 then A (Fin.tail i) (Fin.tail j) else .zero

def companion {r n : ℕ} (B : Entries r n) : Entries r (n+1) := fun i j =>
  if (j 0).val+1<r then
    if (i 0).val=(j 0).val+1 ∧ same (Fin.tail i) (Fin.tail j) then .one else .zero
  else
    .add (if (i 0).val=0 then B (Fin.tail i) (Fin.tail j) else .zero)
      (.neg (if (i 0).val=1 ∧ same (Fin.tail i) (Fin.tail j) then .one else .zero))

structure Stage (r n : ℕ) where
  generator : Fin n → Entries r n
  next : Entries r n
  nextInv : Entries r n

def extend {r n : ℕ} (P : Stage r n) : Stage r (n+1) :=
  let Y := companion P.next
  let C := lift P.nextInv
  let Yinv := product (plus (power Y (r-1)) (scalar .one)) C
  { generator := Fin.cons Y (fun j => lift (P.generator j))
    next := product (power Y (r+1)) C
    nextInv := plus (power Yinv r) Yinv }

def build (r : ℕ) : (n : ℕ) → Stage r n
  | 0 => ⟨Fin.elim0,scalar .first,scalar .reciprocal⟩
  | n+1 => extend (build r n)

end Lax641446.TowerCompanion
end

-- Lax641446.TowerCoordinateBounds
section
namespace Lax641446.TowerCoordinateBounds
end Lax641446.TowerCoordinateBounds
end

-- Lax641446.TowerMonomialBounds
section
namespace Lax641446.TowerMonomialBounds

open Module Lax641446.TowerField Lax641446.TowerInfinity Lax641446.TowerIntegral Lax641446.TowerLocalBasis

open scoped BigOperators

variable {K : Type} [Field K]

def exponent (r n : ℕ) : ℕ := n*r*r^(n+1)

end Lax641446.TowerMonomialBounds
end

-- Lax641446.TowerPowerTest
section
namespace Lax641446.TowerPowerTest

open Module Lax641446.TowerField Lax641446.TowerLocalBasis

open Lax641446.TowerIntegral Lax641446.TowerCoordinateBounds Lax641446.TowerMonomialBounds

open scoped TensorProduct

open Polynomial

variable {K : Type} [Field K]

def powerIndex (q M : ℕ) := Nat.log q (M+1)+1

end Lax641446.TowerPowerTest
end

-- Lax641446.TowerCompanionPowers
section
namespace Lax641446.TowerCompanionPowers

open Lax641446.TowerCompanion Lax641446.TowerField Lax641446.TowerInfinity

def word {r n : ℕ} (u : Index r n) : Entries r n :=
  (List.ofFn (fun i : Fin n => power ((build r n).generator i) (u i).val)).foldr product (scalar .one)

def iteratePower {r n : ℕ} (q : ℕ) (A : Entries r n) : ℕ → Entries r n
  | 0 => A
  | k+1 => power (iteratePower q A k) q

def coefficient {r n : ℕ} (pos : 0<r) (q k : ℕ) (j u : Index r n) : Term :=
  iteratePower q (word u) k j (fun _ => ⟨0,pos⟩)

end Lax641446.TowerCompanionPowers
end

-- Lax641446.TowerPolynomialData
section
namespace Lax641446.TowerPolynomialData

open Polynomial Lax641446.TowerCompanion

abbrev Dense (F : Type) := List F

namespace Dense

variable {F : Type}

def add [Add F] : Dense F → Dense F → Dense F
  | [],b => b
  | a,[] => a
  | c::a,d::b => (c+d)::add a b

def neg [Neg F] (a : Dense F) : Dense F := a.map (-·)

def mul [Zero F] [Add F] [Mul F] : Dense F → Dense F → Dense F
  | [],_ => []
  | c::a,b => add (b.map (c*·)) (0::mul a b)

def pow [Zero F] [One F] [Add F] [Mul F] (a : Dense F) : ℕ → Dense F
  | 0 => [1]
  | n+1 => mul (pow a n) a

def coeff [Zero F] (p : Dense F) (n : ℕ) : F := p[n]?.getD 0

def first [Zero F] [DecidableEq F] (p : Dense F) : ℕ := p.findIdx (fun c => decide (c≠0))

end Dense

structure Fraction (F : Type) where
  num : Dense F
  den : Dense F
  deriving Repr

namespace Fraction

variable {F : Type} [Field F]

def natural (p : Dense F) : Fraction F := ⟨p,[1]⟩

def add (a b : Fraction F) : Fraction F :=
  ⟨Dense.add (Dense.mul a.num b.den) (Dense.mul b.num a.den),Dense.mul a.den b.den⟩

def neg (a : Fraction F) : Fraction F := ⟨Dense.neg a.num,a.den⟩

def mul (a b : Fraction F) : Fraction F := ⟨Dense.mul a.num b.num,Dense.mul a.den b.den⟩

def pow (a : Fraction F) (k : ℕ) : Fraction F := ⟨Dense.pow a.num k,Dense.pow a.den k⟩

def inv (a : Fraction F) : Fraction F := ⟨a.den,a.num⟩

def run (a b : Fraction F) : Term → Fraction F
  | .zero => natural []
  | .one => natural [1]
  | .first => a
  | .reciprocal => b
  | .add p q => add (run a b p) (run a b q)
  | .neg p => neg (run a b p)
  | .mul p q => mul (run a b p) (run a b q)

end Fraction

end Lax641446.TowerPolynomialData
end

-- Lax641446.TowerNegativeRows
section
namespace Lax641446.TowerNegativeRows

open Lax641446.TowerIntegral Lax641446.TowerPolynomialData Polynomial

open scoped BigOperators

variable {F k : Type} [Field F] [Field k] {m : ℕ}

def product (ps : List (Dense F)) := ps.foldr Dense.mul [1]

def denominator (a : Fin m → Fraction F) := product (List.ofFn fun j => (a j).den)

def column (a : Fin m → Fraction F) (j : Fin m) :=
  Dense.mul (a j).num (product (List.ofFn fun i => if i=j then [1] else (a i).den))

def count [DecidableEq F] (a : Fin m → Fraction F) (h : ℕ) := Dense.first (denominator a)-h

def entry (a : Fin m → Fraction F) (i : ℕ) (j : Fin m) := Dense.coeff (column a j) i

end Lax641446.TowerNegativeRows
end

-- Lax641446.TowerPowerColumns
section
namespace Lax641446.TowerPowerColumns

open Lax641446.TowerCompanion Lax641446.TowerPolynomialData Lax641446.TowerField

open Lax641446.TowerNegativeRows Lax641446.TowerLocalBasis

variable {F K : Type} [Field F] [Field K] {r n : ℕ}

def variableAt : Option F → Fraction F
  | none => ⟨[1],[0,1]⟩
  | some a => ⟨[a,1],[1]⟩

def start (r : ℕ) (x : Fraction F) := ((x.inv.pow r).add x.inv).inv

def factor (r H e : ℕ) (x : Fraction F) :=
  (x.pow e).mul (((x.pow r).add x.neg).pow H).inv

def column (pos : 0<r) (q l H e : ℕ) (u : Option F) (j i : Index r n) : Fraction F :=
  let x := variableAt u
  let a := start r x
  ((factor r H e x).pow (q^l)).mul (Fraction.run a a.inv
    (Lax641446.TowerCompanionPowers.coefficient pos q l j i))

end Lax641446.TowerPowerColumns
end

-- Lax641446.TowerPackedColumns
section
namespace Lax641446.TowerPackedColumns

open Lax641446.TowerField Lax641446.TowerGroundSpace Lax641446.TowerGlobalSpace

open Lax641446.TowerCompanion Lax641446.TowerPowerColumns

variable {F K : Type} [Field F] [Field K] [Algebra F K] {r n w : ℕ}

def decode (r n w : ℕ) (a : Fin (r^n*w)) : Index r n × Fin w :=
  let p := finProdFinEquiv.symm a
  (finFunctionFinEquiv.symm p.1,p.2)

end Lax641446.TowerPackedColumns
end

-- Lax641446.TowerGroundMatrix
section
namespace Lax641446.TowerGroundMatrix

open Lax641446.TowerField Lax641446.TowerCompanion Lax641446.TowerPolynomialData

open Lax641446.TowerPackedColumns Lax641446.TowerPowerTest Lax641446.TowerGlobalSpace

open Lax641446.TowerMonomialBounds Lax641446.TowerNegativeRows

open Lax641446.TowerJets

variable {F K : Type} [Field F] [Field K] [Algebra F K] {r n w : ℕ}

def allowance (r n : ℕ) := (r^n-1)*exponent r n

def limit (r n : ℕ) := r^n*(allowance r n+exponent r n)

def steps (r n q : ℕ) := powerIndex q (limit r n)

def pole (r : ℕ) (u : Option F) := u.elim (r+1) (fun _ => 0)

def columns (pos : 0<r) (q H w : ℕ) (u : Option F) (j : Index r n)
    (a : Fin (r^n*w)) : Fraction F :=
  let z := decode r n w a
  Lax641446.TowerPowerColumns.column pos q (steps r n q) H z.2.val u j z.1

def width (r H : ℕ) := (r+1)*H+1

end Lax641446.TowerGroundMatrix
end

-- Lax641446.TowerMatrixValues
section
namespace Lax641446.TowerMatrixValues

open Lax641446.TowerField Lax641446.TowerZeroCount Lax641446.TowerPackedColumns

variable {F K : Type} [Field F] [Field K] [Algebra F K] {r n w : ℕ}

def entry (r n H w : ℕ) (v : Fin (n+1) → F) (a : Fin (r^n*w)) :=
  let z := decode r n w a
  let t := v (Fin.last n)
  (t^z.2.val / (t^r-t)^H) * ∏ i : Fin n, v i.castSucc ^ (z.1 i).val

def evaluate (r n H w : ℕ) (v : Fin (n+1) → F) (x : Fin (r^n*w) → F) :=
  ∑ a, x a * entry r n H w v a

end Lax641446.TowerMatrixValues
end

-- Lax641446.TowerTupleList
section
namespace Lax641446.TowerTupleList

open Lax641446.TowerZeroCount Lax641446.TowerField

variable {F K : Type} [Field F] [DecidableEq F] [Field K] [Algebra F K] {q : ℕ}

def addPoly (s : ℕ) (x : F) := x^(2^s)+x

def extend (field : List F) (s : ℕ) (xs : List F) :=
  let x := xs.headD 0
  (field.filter fun y => decide (addPoly s y=x^(2^s+1)/addPoly s x)).map (·::xs)

def enumerate (e : Fin q ≃ F) (s : ℕ) : ℕ → List (List F)
  | 0 => ((List.ofFn e).filter fun x => decide (addPoly s x ≠ 0)).map (fun a => [a])
  | n+1 => (enumerate e s n).flatMap (extend (List.ofFn e) s)

def tuple (e : Fin q ≃ F) (s n : ℕ) (j : Fin (enumerate e s n).length) : Fin (n+1) → F :=
  fun i => ((enumerate e s n).get j)[i.val]?.getD 0

variable [Fintype F] [CharP F 2]

end Lax641446.TowerTupleList
end

-- Lax641446.TowerMatrixCode
section
namespace Lax641446.TowerMatrixCode

open Lax641446.TowerTupleList Lax641446.TowerGroundMatrix Lax641446.TowerMatrixValues

open Lax641446.TowerAlgorithmBounds Lax641446.EvaluationPencil

variable {F : Type} [Field F] [DecidableEq F] {q : ℕ}

def bound (r n : ℕ) := window r n (r^n)

def dimension (r n : ℕ) := r^n*width r (bound r n)

def values (e : Fin q ≃ F) (s n : ℕ) (x : Fin (dimension (2^s) n) → F)
    (j : Fin (enumerate e s n).length) :=
  evaluate (2^s) n (bound (2^s) n) (width (2^s) (bound (2^s) n)) (tuple e s n j) x

end Lax641446.TowerMatrixCode
end

-- Lax641446.TowerEquationList
section
namespace Lax641446.TowerEquationList

open Lax641446.RowElimination Lax641446.TowerMatrixCode Lax641446.TowerGroundMatrix

open Lax641446.TowerNegativeRows Lax641446.TowerTupleList Lax641446.EvaluationPencil

variable {F : Type} [Field F] [DecidableEq F] {q r : ℕ}

def places (e : Fin q ≃ F) (r : ℕ) :=
  none :: (((List.ofFn e).filter (fun a => decide (a^r=a))).map some)

def rows (pos : 0<r) (n q H : ℕ) (u : Option F) (k : Fin (r^n)) :
    List (Row F (r^n*width r H)) :=
  let a := columns pos q H (width r H) u (finFunctionFinEquiv.symm k)
  let h := allowance r n + pole r u*q^(steps r n q)
  List.ofFn fun i : Fin (count a h) => tabulate (entry a i)

def equations (e : Fin q ≃ F) (pos : 0<r) (n H : ℕ) :=
  (places e r).flatMap fun u => (List.finRange (r^n)).flatMap (rows pos n q H u)

def generators (e : Fin q ≃ F) (s n : ℕ) :=
  let A := equations e (by positivity : 0<2^s) n (bound (2^s) n)
  (solve A).map fun v => tabulate (values e s n v)

axiom span_bound [Fintype F] [CharP F 2] (e : Fin q ≃ F) (s : ℕ) (positive : 0<s)
    (size : Fintype.card F=(2^s)^2) (n : ℕ) (room : 2^s+1<Fintype.card F-2^s)
    (rate : ℝ) (budget : 2*((2^s:ℕ)+1:ℕ)≤rate*(Fintype.card F-2^s:ℕ)) :
    let C := space (generators e s n)
    (generators e s n).length=dimension (2^s) n ∧
      (2^s)^n ≤ Module.finrank F C ∧ NormControl C rate

end Lax641446.TowerEquationList
end
