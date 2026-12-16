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
