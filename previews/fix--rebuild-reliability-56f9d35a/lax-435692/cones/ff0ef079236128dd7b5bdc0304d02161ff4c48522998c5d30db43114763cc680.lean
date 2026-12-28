-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.MvPolynomial.Degrees
import Mathlib.Algebra.MvPolynomial.PDeriv
import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.LocalExtr.Rolle
import Mathlib.Analysis.Complex.Basic
import Mathlib.Analysis.Convex.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.List.Sort
import Mathlib.RingTheory.Ideal.Colon
import Mathlib.RingTheory.Ideal.Operations
import Mathlib.RingTheory.Noetherian.Defs
import Mathlib.RingTheory.Polynomial.Basic

-- Lax435692.IdealChain
section
namespace Lax435692.IdealChain
end Lax435692.IdealChain
end

-- Lax435692.Derivatives
section
namespace Lax435692.Derivatives

open IdealChain

variable {K R : Type*} [CommRing K] [CommRing R] [Algebra K R]

def jets (D : Derivation K R R) (p : R) (k : ℕ) : R := D^[k] p

end Lax435692.Derivatives
end

-- Lax435692.LieDerivative
section
namespace Lax435692.LieDerivative

open MvPolynomial Derivatives

abbrev Poly (K : Type*) [CommRing K] (n : ℕ) := MvPolynomial (Fin n) K

variable {K : Type*} [CommRing K] {n : ℕ}

noncomputable def lie (v : Fin n → Poly K n) : Derivation K (Poly K n) (Poly K n) :=
  mkDerivation K v

end Lax435692.LieDerivative
end

-- Lax435692.Hermite
section
namespace Lax435692.Hermite
end Lax435692.Hermite
end

-- Lax435692.ScalarEquation
section
namespace Lax435692.ScalarEquation

open Set Hermite

variable {K : Type*} [NontriviallyNormedField K]

def Equation (m : ℕ) (F : ℕ → K → K) (A : ℕ → K → K) (I : Set K) : Prop :=
  ∀ t ∈ I, F m t = ∑ i ∈ Finset.range m, A (i+1) t * F (m-(i+1)) t

noncomputable def jetsOf (f : K → K) (j : ℕ) := iteratedDeriv j f

end Lax435692.ScalarEquation
end

-- Lax435692.Trajectory
section
namespace Lax435692.Trajectory

open Set Filter LieDerivative MvPolynomial Derivatives

open scoped Topology

variable {K : Type*} [NontriviallyNormedField K] {n : ℕ}

abbrev Test (K : Type*) [NontriviallyNormedField K] (n : ℕ) := Poly K (n+1)

abbrev FieldData (K : Type*) [NontriviallyNormedField K] (n : ℕ) :=
  Fin n → Test K n

def graph (x : K → Fin n → K) (t : K) : Fin (n+1) → K := Fin.cons t (x t)

noncomputable def observe (x : K → Fin n → K) (p : Test K n) (t : K) : K :=
  eval (graph x t) p

noncomputable def extended (v : FieldData K n) : Fin (n+1) → Test K n :=
  Fin.cons 1 v

def Solves (v : FieldData K n) (x : K → Fin n → K) (U : Set K) : Prop :=
  (∀ i, AnalyticOnNhd K (fun t => x t i) U) ∧
  ∀ t ∈ U, ∀ᶠ u in 𝓝 t, ∀ i, HasDerivAt (fun s => x s i) (observe x (v i) u) u

def Identity (v : FieldData K n) (p : Test K n) (m : ℕ) (a : ℕ → Test K n) : Prop :=
  let q := jets (lie (extended v)) p
  q m = ∑ i ∈ Finset.range m, a (i+1) * q (m-(i+1))

end Lax435692.Trajectory
end

-- Lax435692.Restriction
section
namespace Lax435692.Restriction

open LieDerivative Derivatives Trajectory ScalarEquation

variable {K : Type*} [NontriviallyNormedField K] {n : ℕ} {v : FieldData K n}
    {x : K → Fin n → K} {U : Set K}

axiom restrict (hx : Solves v x U) {p : Test K n} {m : ℕ} {a : ℕ → Test K n}
    (h : Identity v p m a) :
    Equation m (jetsOf (observe x p)) (fun k => observe x (a k)) U

end Lax435692.Restriction
end
