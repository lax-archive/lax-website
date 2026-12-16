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

def nonholonomyBound (n d q : ℕ) : ℕ :=
  if d = 2 then
    1 + 2 ^ (2 * n - 1) * q ^ (2 * n) *
      ∑ j ∈ Finset.range n, (j + 2) ^ (2 * n)
  else
    2 ^ (d - 2) * (1 + 2 ^ (2 * n * (d - 2) - 2) * q ^ (2 * n) *
      ∑ j ∈ Finset.range n, (j + 4) ^ (2 * n))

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

-- Lax428416.PolynomialNonholonomy
section
namespace Lax428416.PolynomialNonholonomy

open PolynomialData BracketFiltration

axiom bracket_bound {𝕜 ι : Type*} [RCLike 𝕜] {n d q : ℕ}
    (Q : ι → Fin n → Poly 𝕜 n) (hq : 1 ≤ q)
    (hQ : ∀ a i, (Q a i).totalDegree ≤ q)
    (hd : Module.finrank 𝕜 (allValues (fun a => field (Q a))) = d)
    (hd₂ : 2 ≤ d) :
    spansAt (fun a => field (Q a)) (nonholonomyBound n d q)

end Lax428416.PolynomialNonholonomy
end
