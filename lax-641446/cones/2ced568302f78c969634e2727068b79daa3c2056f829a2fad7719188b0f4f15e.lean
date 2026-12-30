-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.CharP.Two
import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Algebra.Polynomial.Splits
import Mathlib.Algebra.Polynomial.Taylor
import Mathlib.Data.Nat.Log
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.FieldTheory.IsAlgClosed.Basic
import Mathlib.FieldTheory.RatFunc.AsPolynomial
import Mathlib.FieldTheory.Separable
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

/-- Solutions in a field over the rational base evaluate all global functions. -/
def AllowsEvaluation {K : Type} [Field K] {r n : ℕ} (L : Level K r n) : Prop :=
  ∀ (T : Type) [Field T] (base : RatFunc K →+* T) (y : Fin (n+1) → T),
    y (Fin.last n)=base RatFunc.X⁻¹ →
    (∀ i : Fin n, (y i.castSucc)^r+y i.castSucc=rhs r (y i.succ)) →
    ∃ φ : L.F →+* T, (∀ c, φ (algebraMap (RatFunc K) L.F c)=base c) ∧
      ∀ i, φ (L.x i)=y i

end

end Lax641446.TowerField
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

-- Lax641446.TowerAmbient
section
namespace Lax641446.TowerAmbient

open Polynomial Lax641446.TowerIntegral

open scoped BigOperators Classical

noncomputable section

variable {K : Type} [Field K]

abbrev Num (A : Finset K) (H : ℕ) := degreeLT K ((A.card+1)*H+1)

def denominator (A : Finset K) (H : ℕ) : Polynomial K := ∏ a∈A,(X-C a)^H

def value {F : Type} [Field F] (ι : K →+* F) (v : F) (A : Finset K) (H : ℕ) (p : Num A H) : F :=
  (p:Polynomial K).eval₂ ι v / (denominator A H).eval₂ ι v

def coordinates (N : ℕ) (A : Finset K) (H : ℕ) : (Fin N → Num A H) →ₗ[K] (Fin N → RatFunc K) where
  toFun P i := value (algebraMap K (RatFunc K)) RatFunc.X⁻¹ A H (P i)
  map_add' P Q := by ext i; simp [value,eval₂_add,add_div]
  map_smul' c P := by
    ext i
    let v := (RatFunc.X : RatFunc K)⁻¹
    let d := aeval v (denominator A H)
    change aeval v (c • (P i : Polynomial K))/d=c • (aeval v (P i : Polynomial K)/d)
    rw [map_smul,Algebra.smul_def,Algebra.smul_def,mul_div_assoc]

end

end Lax641446.TowerAmbient
end

-- Lax641446.TowerNormPolynomial
section
namespace Lax641446.TowerNormPolynomial

open Polynomial Lax641446.TowerIntegral

open scoped BigOperators Classical

noncomputable section

variable {K : Type} [Field K]

def translate (a : K) : Polynomial K →+* PowerSeries K := coeToPowerSeries.ringHom.comp (taylorEquiv a).toRingHom

def finitePoint (a : K) : RatFunc K →+* LaurentSeries K :=
  IsFractionRing.lift (g:=(incl K).comp (translate a))
    ((IsFractionRing.injective (PowerSeries K) (LaurentSeries K)).comp ((coe_injective K).comp (taylor_injective a)))

end

end Lax641446.TowerNormPolynomial
end

-- Lax641446.TowerParameter
section
namespace Lax641446.TowerParameter

open Lax641446.TowerIntegral Lax641446.TowerNormPolynomial Polynomial

noncomputable section

variable (K : Type) [Field K]

def reciprocal : RatFunc K →+* RatFunc K :=
  IsFractionRing.lift (A:=Polynomial K) (K:=RatFunc K) (L:=RatFunc K) (g:=(aeval ((RatFunc.X : RatFunc K)⁻¹)).toRingHom)
    (by change Function.Injective (aeval ((RatFunc.X : RatFunc K)⁻¹))
        exact transcendental_iff_injective.mp (show Transcendental K (RatFunc.X : RatFunc K)⁻¹ by
          change ¬ IsAlgebraic K (RatFunc.X : RatFunc K)⁻¹
          rw [IsAlgebraic.inv_iff]; exact RatFunc.transcendental_X))

def chart (a : K) := (finitePoint a).comp (reciprocal K)

open scoped RatFunc in
def atInfinity : RatFunc K →+* LaurentSeries K := algebraMap _ _

end

end Lax641446.TowerParameter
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

open Module Lax641446.TowerField Lax641446.TowerParameter Lax641446.TowerIntegral

open scoped Classical TensorProduct

noncomputable section

variable {K : Type} [Field K]

def regular {A : Type} [CommRing A] [Algebra (LaurentSeries K) A] (x : A) : Prop :=
  ((algebraMap (LaurentSeries K) A).comp (incl K)).IsIntegralElem x

def numbering (r n : ℕ) : (Fin n → Fin r) ≃ Fin (r^n) :=
  Fintype.equivOfCardEq (by simp)

def place (K : Type) [Field K] : Option K → RatFunc K →+* LaurentSeries K
  | none => atInfinity K
  | some a => chart K a

end

end Lax641446.TowerLocalBasis
end

-- Lax641446.TowerJets
section
namespace Lax641446.TowerJets

open Module Polynomial Lax641446.TowerField Lax641446.TowerAmbient Lax641446.TowerLocalBasis Lax641446.TowerIntegral

open scoped Classical TensorProduct

noncomputable section

variable {K : Type} [Field K] {r n : ℕ}

abbrev Numerators (N : ℕ) (A : Finset K) (H : ℕ) := Fin N → Num A H

def fieldValue (L : Level K r n) (A : Finset K) (H : ℕ) (P : Numerators (r^n) A H) : L.F :=
  L.basis.equivFun.symm (fun j => coordinates (r^n) A H P (numbering r n j))

def localValue (L : Level K r n) (u : Option K) (d : ℕ) (x : L.F) :
    letI := (place K u).toAlgebra
    LaurentSeries K ⊗[RatFunc K] L.F :=
  letI := (place K u).toAlgebra
  (incl K PowerSeries.X)^d • (1 ⊗ₜ[RatFunc K] x)

def regularAt (L : Level K r n) (u : Option K) (d : ℕ) (x : L.F) : Prop :=
  letI := (place K u).toAlgebra
  regular (K:=K) (localValue L u d x)

end

end Lax641446.TowerJets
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

noncomputable def scale (K : Type) [Field K] (r H e : ℕ) : RatFunc K :=
  let x := (RatFunc.X : RatFunc K)⁻¹
  x^e / (x^r-x)^H

end Lax641446.TowerPowerColumns
end

-- Lax641446.TowerGlobalSpace
section
namespace Lax641446.TowerGlobalSpace

open Module Polynomial Lax641446.TowerField Lax641446.TowerJets

open scoped Classical

noncomputable section

variable {K : Type} [Field K]

def allowed {r n : ℕ} (L : Level K r n) (d : ℕ) (x : L.F) : Prop :=
  (∀ a : K,regularAt L (some a) 0 x) ∧ regularAt L none d x

end

end Lax641446.TowerGlobalSpace
end

-- Lax641446.TowerGroundSpace
section
namespace Lax641446.TowerGroundSpace
end Lax641446.TowerGroundSpace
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

noncomputable def sectionAt (L : Level K r n) (H : ℕ) (x : Fin (r^n*w) → F) : L.F :=
  ∑ a, let z := decode r n w a
       (RatFunc.C (algebraMap F K (x a)) * scale K r H z.2.val) • L.basis z.1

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

def block [DecidableEq F] (pos : 0<r) (q H d : ℕ) (u : Option F) (x : Fin (r^n*w) → F) :=
  let h := allowance r n + d*q^(steps r n q)
  ∀ j : Index r n, ∀ i : Fin (count (columns pos q H w u j) h),
    ∑ a, x a*entry (columns pos q H w u j) i a=0

def width (r H : ℕ) := (r+1)*H+1

def constraints [Fintype F] [DecidableEq F] (pos : 0<r) (n H : ℕ) (x : Fin (r^n*width r H) → F) :=
  ∀ u : Option F, (∀ a, u=some a → a^r=a) →
    block (n:=n) (w:=width r H) pos (Fintype.card F) H (pole r u) u x

def test [Fintype F] [DecidableEq F] (pos : 0<r) (n H : ℕ) (x : Fin (r^n*width r H) → F) : Bool :=
  @decide (constraints pos n H x) (by unfold constraints block; dsimp only; infer_instance)

axiom global_test [Fintype F] [DecidableEq F] [CharP K 2] [IsAlgClosed K]
    (s : ℕ) (positive : 0<s) (size : Fintype.card F=(2^s)^2)
    (n H : ℕ) (L : Level K (2^s) n) (liftable : AllowsEvaluation L)
    (x : Fin ((2^s)^n*width (2^s) H) → F) :
    test (by positivity : 0<2^s) n H x=true ↔ allowed L (2^s+1) (sectionAt L H x)

end Lax641446.TowerGroundMatrix
end
