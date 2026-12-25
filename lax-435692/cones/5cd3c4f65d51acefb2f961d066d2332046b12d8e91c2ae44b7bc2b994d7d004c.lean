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
import Mathlib.Data.Finsupp.Weight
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

-- Lax435692.Trajectory
section
namespace Lax435692.Trajectory

open Set Filter LieDerivative MvPolynomial Derivatives

open scoped Topology

variable {K : Type*} [NontriviallyNormedField K] {n : ℕ}

abbrev Test (K : Type*) [NontriviallyNormedField K] (n : ℕ) := Poly K (n+1)

abbrev FieldData (K : Type*) [NontriviallyNormedField K] (n : ℕ) :=
  Fin n → Test K n

end Lax435692.Trajectory
end

-- Lax435692.Universal
section
namespace Lax435692.Universal

open LieDerivative Derivatives Trajectory MvPolynomial

abbrev Exponents (n d : ℕ) := {e : Fin (n+1) →₀ ℕ // e.degree ≤ d}

noncomputable instance (n d : ℕ) : Fintype (Exponents n d) :=
  (Finsupp.finite_of_degree_le (σ := Fin (n+1)) d).fintype

abbrev Param (n d : ℕ) := Option (Fin (n+1) × Exponents n d)

abbrev Coeffs (K : Type*) [CommRing K] (n d : ℕ) := MvPolynomial (Param n d) K

abbrev Family (K : Type*) [CommRing K] (n d : ℕ) := Poly (Coeffs K n d) (n+1)

variable {K : Type*} [NontriviallyNormedField K] {n d : ℕ}

noncomputable def block (K : Type*) [NontriviallyNormedField K] (n d : ℕ) (b : Fin (n+1)) :
    Family K n d := ∑ e : Exponents n d, monomial e.val (X (some (b,e)))

noncomputable def velocity (K : Type*) [NontriviallyNormedField K] (n d : ℕ) :
    Fin (n+1) → Family K n d := Fin.cons (C (X none)) fun i => block K n d i.succ

def Relation (m : ℕ) (a : ℕ → Family K n d) : Prop :=
  let q := jets (lie (velocity K n d)) (block K n d 0)
  q m = ∑ i ∈ Finset.range m, a (i+1) * q (m-(i+1))

noncomputable def values (d : ℕ) (v : FieldData K n) (p : Test K n) (r : K) : Param n d → K
  | none => r
  | some (b,e) => coeff e.val (Fin.cons (α := fun _ => Test K n) p v b)

noncomputable def specialize (d : ℕ) (v : FieldData K n) (p : Test K n) (r : K) :
    Family K n d →+* Test K n := MvPolynomial.map (eval (values d v p r))

noncomputable def fieldAt (r : K) (v : FieldData K n) : Fin (n+1) → Test K n :=
  Fin.cons (C r) v

def ScaledIdentity (r : K) (v : FieldData K n) (p : Test K n) (m : ℕ)
    (a : ℕ → Test K n) : Prop :=
  let q := jets (lie (fieldAt r v)) p
  q m = ∑ i ∈ Finset.range m, a (i+1) * q (m-(i+1))

universe u

axiom specialize_relation {m : ℕ} {a : ℕ → Family K n d} (h : Relation m a)
    {v : FieldData K n} {p : Test K n}
    (hv : ∀ i, (v i).totalDegree ≤ d) (hp : p.totalDegree ≤ d) (r : K) :
    ScaledIdentity r v p m (fun i => specialize d v p r (a i))

end Lax435692.Universal
end
