-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.MvPolynomial.Degrees
import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.InnerProductSpace.PiL2

-- Lax428416.Trajectory
section
namespace Lax428416.Trajectory

open Filter

open scoped Topology

abbrev Point (𝕜 : Type*) [RCLike 𝕜] (n : ℕ) := EuclideanSpace 𝕜 (Fin n)

variable {𝕜 : Type*} [RCLike 𝕜] {n : ℕ}

def IsTrajectory (ξ : Point 𝕜 n → Point 𝕜 n) (γ : 𝕜 → Point 𝕜 n) : Prop :=
  γ 0 = 0 ∧ AnalyticAt 𝕜 γ 0 ∧ ∀ᶠ t in 𝓝 0, HasDerivAt γ (ξ (γ t)) t

noncomputable def order (P : Point 𝕜 n → 𝕜) (γ : 𝕜 → Point 𝕜 n) : ℕ∞ :=
  analyticOrderAt (fun t => P (γ t)) 0

end Lax428416.Trajectory
end

-- Lax428416.NoetherianChain
section
namespace Lax428416.NoetherianChain

open Trajectory Filter

open scoped Topology

abbrev GraphPoly (𝕜 : Type*) [RCLike 𝕜] (n m : ℕ) := MvPolynomial (Fin n ⊕ Fin m) 𝕜

variable {𝕜 : Type*} [RCLike 𝕜] {n m : ℕ}

noncomputable def restrict (f : Fin m → Point 𝕜 n → 𝕜)
    (P : GraphPoly 𝕜 n m) (x : Point 𝕜 n) : 𝕜 :=
  MvPolynomial.eval (Sum.elim (fun j => x j) (fun i => f i x)) P

def IsChain (f : Fin m → Point 𝕜 n → 𝕜) (α : ℕ) : Prop :=
  1 ≤ α ∧ (∀ i, AnalyticAt 𝕜 (f i) 0) ∧
    ∃ G : Fin m → Fin n → GraphPoly 𝕜 n m,
      (∀ i j, (G i j).totalDegree ≤ α) ∧
      ∀ i j, ∀ᶠ x in 𝓝 0,
        fderiv 𝕜 (f i) x (EuclideanSpace.single j 1) = restrict f (G i j) x

noncomputable def graphField (f : Fin m → Point 𝕜 n → 𝕜)
    (Q : Fin n → GraphPoly 𝕜 n m) (x : Point 𝕜 n) : Point 𝕜 n :=
  WithLp.toLp 2 (fun j => restrict f (Q j) x)

end Lax428416.NoetherianChain
end

-- Lax428416.PolynomialData
section
namespace Lax428416.PolynomialData

open Trajectory

open scoped BigOperators

variable {𝕜 : Type*} [RCLike 𝕜] {n : ℕ}

def bound (n p q : ℕ) : ℕ :=
  2 ^ (2 * n - 1) * ∑ j ∈ Finset.range n, (p + j * (q - 1)) ^ (2 * n)

end Lax428416.PolynomialData
end

-- Lax428416.NoetherianMultiplicity
section
namespace Lax428416.NoetherianMultiplicity

open Trajectory NoetherianChain PolynomialData

axiom multiplicity_le {𝕜 : Type*} [RCLike 𝕜] {n m α p q μ : ℕ}
    (f : Fin m → Point 𝕜 n → 𝕜) (hf : IsChain f α)
    (P : GraphPoly 𝕜 n m) (hP : P.totalDegree ≤ p)
    (Q : Fin n → GraphPoly 𝕜 n m) (hQ : ∀ j, (Q j).totalDegree ≤ q)
    (γ : 𝕜 → Point 𝕜 n) (hreg : graphField f Q 0 ≠ 0)
    (hγ : IsTrajectory (graphField f Q) γ) (hμ : order (restrict f P) γ = μ) :
    μ ≤ bound (n + m) p (q + α)

end Lax428416.NoetherianMultiplicity
end
