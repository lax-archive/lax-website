-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.CharP.Two
import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Algebra.Polynomial.Splits
import Mathlib.Algebra.Polynomial.Taylor
import Mathlib.Data.List.OfFn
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

-- Lax641446.TowerDescent
section
namespace Lax641446.TowerDescent

noncomputable section

variable {F K : Type} [Field F] [Field K] [Algebra F K]

def extend (F K : Type) [Field F] [Field K] [Algebra F K] (m : ℕ) : (Fin m → F) →ₗ[F] (Fin m → K) :=
  LinearMap.pi (fun i => (Algebra.linearMap F K).comp (LinearMap.proj i))

end

end Lax641446.TowerDescent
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

-- Lax641446.TowerGoodFiber
section
namespace Lax641446.TowerGoodFiber

open Lax641446.TowerField Lax641446.TowerInfinity Lax641446.TowerIntegral

open scoped TensorProduct

noncomputable section

variable {K : Type} [Field K]

abbrev Points (r n : ℕ) := Fin n → Fin r

end

end Lax641446.TowerGoodFiber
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

-- Lax641446.TowerNormControl
section
namespace Lax641446.TowerNormControl
end Lax641446.TowerNormControl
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

-- Lax641446.TowerGlobalSpace
section
namespace Lax641446.TowerGlobalSpace

open Module Polynomial Lax641446.TowerField Lax641446.TowerJets

open scoped Classical

noncomputable section

variable {K : Type} [Field K]

def fixed (K : Type) [Field K] (r : ℕ) : Finset K := ((X^r-X : Polynomial K).roots).toFinset

def allowed {r n : ℕ} (L : Level K r n) (d : ℕ) (x : L.F) : Prop :=
  (∀ a : K,regularAt L (some a) 0 x) ∧ regularAt L none d x

end

end Lax641446.TowerGlobalSpace
end

-- Lax641446.TowerGroundSpace
section
namespace Lax641446.TowerGroundSpace

open Module Polynomial Lax641446.TowerField Lax641446.TowerJets Lax641446.TowerGlobalSpace

open scoped Classical

noncomputable section

variable {K : Type} [Field K]

def length (N : ℕ) (A : Finset K) (H : ℕ) := N*((A.card+1)*H+1)

def packing (N : ℕ) (A : Finset K) (H : ℕ) :
    Numerators N A H ≃ₗ[K] (Fin (length N A H) → K) :=
  (LinearEquiv.piCongrRight (fun _ : Fin N => degreeLTEquiv K ((A.card+1)*H+1))).trans
    ((LinearEquiv.curry K K (Fin N) (Fin ((A.card+1)*H+1))).symm.trans
      (LinearEquiv.funCongrLeft K K finProdFinEquiv.symm))

def groundValue (F : Type) [Field F] [Algebra F K] {r n : ℕ} (L : Level K r n) (A : Finset K) (H : ℕ)
    (x : Fin (length (r^n) A H) → F) : L.F :=
  fieldValue L A H ((packing (r^n) A H).symm (Lax641446.TowerDescent.extend F K _ x))

end

end Lax641446.TowerGroundSpace
end

-- Lax641446.TowerGlobalNorm
section
namespace Lax641446.TowerGlobalNorm

open Module Polynomial Lax641446.TowerField Lax641446.TowerGlobalSpace Lax641446.TowerParameter

open Lax641446.TowerIntegral Lax641446.TowerNormPolynomial Lax641446.TowerNormControl

open scoped Classical

noncomputable section

variable {K : Type} [Field K]

def physical {r n : ℕ} (L : Level K r n) (x : L.F) : RatFunc K :=
  reciprocal K (Algebra.norm (RatFunc K) x)

end

end Lax641446.TowerGlobalNorm
end

-- Lax641446.TowerPoints
section
namespace Lax641446.TowerPoints

open scoped Classical BigOperators

noncomputable section

variable (K : Type) [Field K] [Fintype K] [CharP K 2]

def trace (s : ℕ) : K →+ K := (iterateFrobenius K 2 s).toAddMonoidHom + AddMonoidHom.id K

def rhs (s : ℕ) (x : K) := x^(2^s+1) / trace K s x

def good (s : ℕ) := Finset.univ.filter (fun x : K => trace K s x ≠ 0)

def successors (s : ℕ) (x : K) := Finset.univ.filter (fun y : K => trace K s y=rhs K s x)

/-- Tuples list the most recent coordinate first. Level zero is the base field coordinate. -/
def tuples (s : ℕ) : ℕ → Finset (List K)
  | 0 => (good K s).image (fun x => [x])
  | n+1 => (tuples s n).biUnion (fun xs => (successors K s (xs.headD 0)).image (fun y => y::xs))

end

end Lax641446.TowerPoints
end

-- Lax641446.TowerRationalFiber
section
namespace Lax641446.TowerRationalFiber

open Lax641446.TowerField Lax641446.TowerParameter Lax641446.TowerIntegral

open Lax641446.TowerNormPolynomial Lax641446.TowerGoodFiber

open scoped Classical BigOperators

noncomputable section

variable {F k : Type} [Field F] [Fintype F] [CharP F 2] [Field k] [Algebra F k]

abbrev Bases (F : Type) [Field F] [Fintype F] [CharP F 2] (s : ℕ) := ↥(Lax641446.TowerPoints.good F s)

end

end Lax641446.TowerRationalFiber
end

-- Lax641446.TowerZeroCount
section
namespace Lax641446.TowerZeroCount

open Module Polynomial Lax641446.TowerField Lax641446.TowerGoodFiber Lax641446.TowerRationalFiber

open Lax641446.TowerParameter Lax641446.TowerIntegral Lax641446.TowerGlobalSpace Lax641446.TowerGlobalNorm Lax641446.TowerNormPolynomial

open scoped BigOperators Classical

noncomputable section

variable {F k : Type} [Field F] [Fintype F] [CharP F 2] [Field k] [Algebra F k]

abbrev Positions (F : Type) [Field F] [Fintype F] [CharP F 2] (s n : ℕ) :=
  Bases F s × Points (2^s) n

structure Atlas (F : Type) [Field F] [Fintype F] [CharP F 2] {k : Type} [Field k] [Algebra F k]
    (s n : ℕ) (L : Level k (2^s) n) where
  branch : Positions F s n → L.F →+* LaurentSeries k
  tuple : Positions F s n → Fin (n+1) → F
  distinct : Function.Injective (fun j => List.ofFn (tuple j))
  coverage : Finset.univ.image (fun j => List.ofFn (tuple j))=Lax641446.TowerPoints.tuples F s n
  initial : ∀ j,tuple j (Fin.last n)=(j.1:F)
  generators : ∀ j i, ∃ z : PowerSeries k,
    z.constantCoeff=algebraMap F k (tuple j i) ∧ branch j (L.x i)=incl k z
  scalars : ∀ j c,branch j (algebraMap (RatFunc k) L.F c)=chart k (algebraMap F k j.1.val) c
  product : ∀ (b : Bases F s) (x : L.F), finitePoint (algebraMap F k b.val) (physical L x)=∏ u,branch (b,u) x

def residue {s n : ℕ} {L : Level k (2^s) n} (D : Atlas F s n L) (x : L.F) (j : Positions F s n) : k :=
  (D.branch j x).coeff 0

end

end Lax641446.TowerZeroCount
end

-- Lax641446.TowerEvaluationCode
section
namespace Lax641446.TowerEvaluationCode

open Module Lax641446.TowerField Lax641446.TowerGlobalSpace Lax641446.TowerGroundSpace Lax641446.TowerZeroCount

open Lax641446.EvaluationPencil

open scoped Classical

noncomputable section

variable {F k : Type} [Field F] [Fintype F] [CharP F 2] [Field k] [Algebra F k]

axiom build [CharP k 2] [IsAlgClosed k] (s : ℕ) (positive : 0<s) (size : Fintype.card F=(2^s)^2)
    (n : ℕ) (L : Level k (2^s) n) (liftable : AllowsEvaluation L) (D : Atlas F s n L) (H : ℕ)
    (W : Submodule F (Fin (length ((2^s)^n) (fixed k (2^s)) H) → F))
    (domain : ∀ x, x∈W ↔ allowed L (2^s+1) (groundValue F L (fixed k (2^s)) H x))
    (room : 2^s+1<Fintype.card F-2^s) (rate : ℝ) (budget : 2*((2^s:ℕ)+1:ℕ)≤rate*(Fintype.card F-2^s:ℕ)) :
    let I := Positions F s n
    ∃ C : Submodule F (Fin (Fintype.card I) → F), Module.finrank F C=Module.finrank F W ∧
      NormControl C rate ∧ ∀ f, f∈C ↔ ∃ x∈W, ∀ j : I,
        algebraMap F k (f (Fintype.equivFin I j))=residue D (groundValue F L (fixed k (2^s)) H x) j

end

end Lax641446.TowerEvaluationCode
end
