-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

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

end Lax428416.BracketFiltration
end
