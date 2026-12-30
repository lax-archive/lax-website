-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.CharP.Two
import Mathlib.Algebra.Polynomial.Roots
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

def place (K : Type) [Field K] : Option K → RatFunc K →+* LaurentSeries K
  | none => atInfinity K
  | some a => chart K a

end

end Lax641446.TowerLocalBasis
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

noncomputable def poly [CommRing F] : Dense F → Polynomial F
  | [] => 0
  | c::p => C c + X*poly p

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

def valid (a : Fraction F) : Prop := Dense.poly a.den≠0

noncomputable def value (a : Fraction F) : RatFunc F :=
  algebraMap (Polynomial F) (RatFunc F) (Dense.poly a.num) /
    algebraMap (Polynomial F) (RatFunc F) (Dense.poly a.den)

end Fraction

end Lax641446.TowerPolynomialData
end

-- Lax641446.TowerNegativeRows
section
namespace Lax641446.TowerNegativeRows

open Lax641446.TowerIntegral Lax641446.TowerPolynomialData Polynomial

open scoped BigOperators

variable {F k : Type} [Field F] [Field k] {m : ℕ}

noncomputable def polyMap (φ : F →+* k) : Polynomial F →+* LaurentSeries k :=
  (incl k).comp (Polynomial.coeToPowerSeries.ringHom.comp (Polynomial.mapRingHom φ))

noncomputable def atParameter (φ : F →+* k) : RatFunc F →+* LaurentSeries k :=
  IsFractionRing.lift (g:=polyMap φ)
    ((IsFractionRing.injective (PowerSeries k) (LaurentSeries k)).comp
      ((Polynomial.coe_injective k).comp (Polynomial.map_injective φ φ.injective)))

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

axiom local_column (φ : F →+* K) (r : ℕ) (large : 1<r) (n : ℕ) (L : Level K r n)
    (q l H e : ℕ) (u : Option F) (j i : Index r n) :
    let a := column (by omega : 0<r) q l H e u j i
    a.valid ∧ atParameter φ a.value = place K (u.map φ)
      ((scale K r H e)^(q^l) * L.basis.repr ((L.basis i)^(q^l)) j)

end Lax641446.TowerPowerColumns
end
