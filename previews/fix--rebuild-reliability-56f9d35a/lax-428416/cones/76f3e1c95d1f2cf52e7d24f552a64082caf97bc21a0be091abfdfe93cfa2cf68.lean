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

-- Lax428416.NoetherianNonholonomy
section
namespace Lax428416.NoetherianNonholonomy

open Trajectory NoetherianChain BracketFiltration

axiom bracket_bound {𝕜 ι : Type*} [RCLike 𝕜] {n m d α q : ℕ}
    (f : Fin m → Point 𝕜 n → 𝕜) (hf : IsChain f α)
    (Q : ι → Fin n → GraphPoly 𝕜 n m) (hq : 1 ≤ q)
    (hQ : ∀ a j, (Q a j).totalDegree ≤ q)
    (hd : Module.finrank 𝕜 (allValues (fun a => graphField f (Q a))) = d)
    (hd₂ : 2 ≤ d) :
    spansAt (fun a => graphField f (Q a)) (nonholonomyBound (n + m) d (q + α))

end Lax428416.NoetherianNonholonomy
end
