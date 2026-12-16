-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.LinearAlgebra.Dimension.Finrank
import Mathlib.LinearAlgebra.Quotient.Basic
import Mathlib.Order.Filter.Germ.Basic

-- Lax428416.Trajectory
section
namespace Lax428416.Trajectory

open Filter

open scoped Topology

abbrev Point (𝕜 : Type*) [RCLike 𝕜] (n : ℕ) := EuclideanSpace 𝕜 (Fin n)

variable {𝕜 : Type*} [RCLike 𝕜] {n : ℕ}

end Lax428416.Trajectory
end

-- Lax428416.LocalMultiplicity
section
namespace Lax428416.LocalMultiplicity

open Trajectory Filter

open scoped Topology

variable {n : ℕ}

def analyticGerms (x : Point ℂ n) : Submodule ℂ (Germ (𝓝 x) ℂ) where
  carrier := {u | ∃ f : Point ℂ n → ℂ, AnalyticAt ℂ f x ∧ Germ.ofFun f = u}
  zero_mem' := ⟨0, analyticAt_const, rfl⟩
  add_mem' := by
    rintro u v ⟨f, hf, rfl⟩ ⟨g, hg, rfl⟩
    exact ⟨f + g, hf.add hg, rfl⟩
  smul_mem' := by
    rintro c u ⟨f, hf, rfl⟩
    exact ⟨c • f, analyticAt_const.smul hf, rfl⟩

noncomputable def localLength (eqs : Set (Point ℂ n → ℂ)) (x : Point ℂ n) : ℕ :=
  let relations := Submodule.span ℂ {u : analyticGerms x |
    ∃ f ∈ eqs, ∃ a : Point ℂ n → ℂ, AnalyticAt ℂ a x ∧
      (u : Germ (𝓝 x) ℂ) = Germ.ofFun (fun y => a y * f y)}
  Module.finrank ℂ ((analyticGerms x) ⧸ relations)

def zeroSet (eqs : Set (Point ℂ n → ℂ)) (δ : ℝ) : Set (Point ℂ n) :=
  {x | x ∈ Metric.ball 0 δ ∧ ∀ f ∈ eqs, f x = 0}

noncomputable def zeroCount (eqs : Set (Point ℂ n → ℂ)) (δ : ℝ) : ℕ :=
  ∑ᶠ x : zeroSet eqs δ, localLength eqs x.val

end Lax428416.LocalMultiplicity
end
