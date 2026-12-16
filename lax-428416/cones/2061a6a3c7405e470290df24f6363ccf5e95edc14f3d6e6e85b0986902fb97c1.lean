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

abbrev Poly (𝕜 : Type*) [RCLike 𝕜] (n : ℕ) := MvPolynomial (Fin n) 𝕜

variable {𝕜 : Type*} [RCLike 𝕜] {n : ℕ}

noncomputable def value (P : Poly 𝕜 n) (x : Point 𝕜 n) : 𝕜 :=
  MvPolynomial.eval (fun i => x i) P

noncomputable def field (Q : Fin n → Poly 𝕜 n) (x : Point 𝕜 n) : Point 𝕜 n :=
  WithLp.toLp 2 (fun i => value (Q i) x)

end Lax428416.PolynomialData
end

-- Lax428416.GraphLift
section
namespace Lax428416.GraphLift

open Trajectory NoetherianChain PolynomialData MvPolynomial Filter

open scoped Topology BigOperators

variable {𝕜 : Type*} [RCLike 𝕜] {n m : ℕ}

noncomputable def graph (f : Fin m → Point 𝕜 n → 𝕜) (x : Point 𝕜 n) : Point 𝕜 (n + m) :=
  WithLp.toLp 2 (Fin.addCases (fun j => x j) (fun i => f i x - f i 0))

noncomputable def liftPoly (f : Fin m → Point 𝕜 n → 𝕜) :
    GraphPoly 𝕜 n m →ₐ[𝕜] Poly 𝕜 (n + m) :=
  aeval (Sum.elim (fun j => X (Fin.castAdd m j)) (fun i => X (Fin.natAdd n i) + C (f i 0)))

noncomputable def coefficients (f : Fin m → Point 𝕜 n → 𝕜)
    (G : Fin m → Fin n → GraphPoly 𝕜 n m) (Q : Fin n → GraphPoly 𝕜 n m) :
    Fin (n + m) → Poly 𝕜 (n + m) :=
  Fin.addCases (fun j => liftPoly f (Q j)) (fun i => liftPoly f (∑ j, G i j * Q j))

axiom tangent (f : Fin m → Point 𝕜 n → 𝕜)
    (G : Fin m → Fin n → GraphPoly 𝕜 n m) (Q : Fin n → GraphPoly 𝕜 n m)
    (hf : ∀ i, AnalyticAt 𝕜 (f i) 0)
    (hG : ∀ i j, ∀ᶠ x in 𝓝 0,
      fderiv 𝕜 (f i) x (EuclideanSpace.single j 1) = restrict f (G i j) x) :
    ∀ᶠ x in 𝓝 0, fderiv 𝕜 (graph f) x (graphField f Q x) =
      field (coefficients f G Q) (graph f x)

end Lax428416.GraphLift
end
