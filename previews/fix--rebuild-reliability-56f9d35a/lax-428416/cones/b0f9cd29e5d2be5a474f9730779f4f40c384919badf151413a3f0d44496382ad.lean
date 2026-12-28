-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Category.ModuleCat.Abelian
import Mathlib.Algebra.Category.ModuleCat.Colimits
import Mathlib.Algebra.Homology.EulerCharacteristic
import Mathlib.AlgebraicTopology.SingularHomology.Basic
import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.InnerProductSpace.Projection.FiniteDimensional
import Mathlib.Analysis.Normed.Module.Normalize
import Mathlib.Topology.FiberBundle.IsHomeomorphicTrivialBundle
import Mathlib.Topology.Homotopy.Equiv
import Mathlib.Topology.Maps.Proper.Basic
import Mathlib.Topology.MetricSpace.HausdorffDistance

-- Lax428416.CoordinateBlowup
section
namespace Lax428416.CoordinateBlowup

open Set Metric Filter

open scoped ComplexConjugate BigOperators

abbrev Normal (d : ℕ) := Fin (d+1) → ℂ

def direction {d : ℕ} (i : Fin (d+1)) (u : Normal d) : Normal d :=
  Function.update u i 1

def blowDown {d : ℕ} (i : Fin (d+1)) (u : Normal d) : Normal d :=
  fun j => u i * direction i u j

axiom analytic_transform {d : ℕ} (i : Fin (d+1)) (a : Normal d) (center : a i = 0)
    (m : ℕ) {F : Type*} [NormedAddCommGroup F] [NormedSpace ℂ F] [CompleteSpace F]
    (f : Normal d → F) (p : FormalMultilinearSeries ℂ (Normal d) F)
    (expansion : HasFPowerSeriesAt f p 0) (vanish : ∀ k < m, p k = 0) :
    ∃ h : Normal d → F, AnalyticAt ℂ h a ∧
      (f ∘ blowDown i) =ᶠ[nhds a] (fun u => (u i)^m • h u) ∧
      h a = p m (fun _ => direction i a)

end Lax428416.CoordinateBlowup
end
