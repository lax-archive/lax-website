-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.MvPolynomial.Degrees
import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.Calculus.VectorField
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

-- Lax428416.BracketFiltration
section
namespace Lax428416.BracketFiltration

open Trajectory

inductive Word (ι : Type*) where
  | generator (i : ι)
  | bracket (u v : Word ι)

def Word.length {ι : Type*} : Word ι → ℕ
  | .generator _ => 1
  | .bracket u v => u.length + v.length

variable {ι 𝕜 : Type*} [RCLike 𝕜] {n : ℕ}
  (V : ι → Point 𝕜 n → Point 𝕜 n)

noncomputable def evaluate : Word ι → Point 𝕜 n → Point 𝕜 n
  | .generator i => V i
  | .bracket u v => VectorField.lieBracket 𝕜 (evaluate u) (evaluate v)

def allValues : Submodule 𝕜 (Point 𝕜 n) :=
  Submodule.span 𝕜 (Set.range fun w => evaluate V w 0)

def spansAt (r : ℕ) : Prop :=
  Submodule.span 𝕜 {x | ∃ w : Word ι, w.length ≤ r ∧ evaluate V w 0 = x} =
    allValues V

open scoped BigOperators

end Lax428416.BracketFiltration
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

-- Lax428416.BracketReduction
section
namespace Lax428416.BracketReduction

open Trajectory PolynomialData BracketFiltration

axiom reduction {𝕜 ι : Type*} [RCLike 𝕜] {n d q : ℕ}
    (V : ι → Fin n → Poly 𝕜 n) (hq : 1 ≤ q)
    (hV : ∀ a i, (V a i).totalDegree ≤ q)
    (hd : Module.finrank 𝕜 (allValues (fun a => field (V a))) = d)
    (hd₂ : 2 ≤ d) :
    ∃ (P : Poly ℂ n) (Q : Fin n → Poly ℂ n) (γ : ℂ → Point ℂ n) (μ : ℕ),
      P.totalDegree ≤ 2 ^ (d - 1) * q ∧
      (∀ i, (Q i).totalDegree ≤ 2 ^ (d - 3) * q) ∧
      field Q 0 ≠ 0 ∧ IsTrajectory (field Q) γ ∧ order (value P) γ = μ ∧
      spansAt (fun a => field (V a)) (2 ^ (d - 2) + 2 ^ (d - 3) * μ)

end Lax428416.BracketReduction
end
