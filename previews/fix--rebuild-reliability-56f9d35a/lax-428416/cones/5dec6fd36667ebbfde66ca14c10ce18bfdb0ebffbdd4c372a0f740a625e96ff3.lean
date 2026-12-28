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

axiom evaluates (f : Fin m → Point 𝕜 n → 𝕜) (P : GraphPoly 𝕜 n m) (x : Point 𝕜 n) :
    value (liftPoly f P) (graph f x) = restrict f P x

end Lax428416.GraphLift
end
